import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../bill/domain/entities/bill_line.dart';
import '../../domain/entities/table_order.dart';
import '../../domain/repositories/order_repository.dart';
import '../mappers/order_mapper.dart';

class SupabaseOrderRepository implements OrderRepository {
  SupabaseOrderRepository(this._client);

  final SupabaseClient _client;
  RealtimeChannel? _channel;
  final _stream = StreamController<List<TableOrder>>.broadcast();
  List<TableOrder>? _cache;
  Timer? _emitDebounce;

  static const _orderSelect = '*, order_lines(*)';

  @override
  Future<List<TableOrder>> fetchOrders() async {
    if (_cache != null) return List.unmodifiable(_cache!);
    _cache = await _loadFromNetwork();
    return List.unmodifiable(_cache!);
  }

  @override
  Stream<List<TableOrder>> watchOrders() async* {
    yield await fetchOrders();
    await _ensureChannel();
    yield* _stream.stream;
  }

  @override
  Future<void> placeOrder({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> lines,
  }) async {
    if (lines.isEmpty) return;
    final orderRow = await _client
        .from('orders')
        .insert(
          OrderMapper.orderToRow(
            tableNumber: tableNumber,
            orderNumber: orderNumber,
          ),
        )
        .select()
        .single();
    final orderId = orderRow['id'] as String;
    await _client.from('order_lines').insert([
      for (final line in lines) OrderMapper.lineToRow(orderId, line),
    ]);
    _cache = null;
    await _emitNow();
  }

  @override
  Future<void> setServed(String orderId, bool served) async {
    await _client.from('orders').update({'is_served': served}).eq('id', orderId);
    _patchLocal(orderId, (o) => o.isServed = served);
  }

  @override
  Future<void> setPrepTime(String orderId, int minutes) async {
    final now = DateTime.now();
    await _client.from('orders').update({
      'prep_minutes': minutes.clamp(1, 180),
      'prep_started_at': now.toUtc().toIso8601String(),
    }).eq('id', orderId);
    _patchLocal(orderId, (o) {
      o.prepMinutes = minutes.clamp(1, 180);
      o.prepStartedAt = now;
    });
  }

  void _patchLocal(String orderId, void Function(TableOrder order) patch) {
    if (_cache == null) return;
    for (final order in _cache!) {
      if (order.id == orderId) {
        patch(order);
        if (!_stream.isClosed) _stream.add(List.unmodifiable(_cache!));
        return;
      }
    }
  }

  Future<void> _ensureChannel() async {
    if (_channel != null) return;
    _channel = _client
        .channel('public:orders')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          callback: (_) => _scheduleEmit(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'order_lines',
          callback: (_) => _scheduleEmit(),
        )
        .subscribe();
  }

  void _scheduleEmit() {
    _emitDebounce?.cancel();
    _emitDebounce = Timer(const Duration(milliseconds: 400), _emitNow);
  }

  Future<void> _emitNow() async {
    try {
      _cache = await _loadFromNetwork();
      if (!_stream.isClosed) _stream.add(List.unmodifiable(_cache!));
    } catch (error, stack) {
      debugPrint('[Orders] refresh failed: $error\n$stack');
    }
  }

  Future<List<TableOrder>> _loadFromNetwork() async {
    final rows = await _client
        .from('orders')
        .select(_orderSelect)
        .order('placed_at', ascending: false);
    return [
      for (final row in rows as List)
        OrderMapper.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  }

  void dispose() {
    _emitDebounce?.cancel();
    _channel?.unsubscribe();
    _stream.close();
  }
}

class InMemoryOrderRepository implements OrderRepository {
  final List<TableOrder> _orders = [];
  int _seq = 1;

  @override
  Future<List<TableOrder>> fetchOrders() async =>
      List<TableOrder>.from(_orders);

  @override
  Stream<List<TableOrder>> watchOrders() => Stream.fromFuture(fetchOrders());

  @override
  Future<void> placeOrder({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> lines,
  }) async {
    _orders.insert(
      0,
      TableOrder(
        id: '${_seq++}',
        tableNumber: tableNumber,
        orderNumber: orderNumber,
        lines: List<BillLine>.from(lines),
        placedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> setServed(String orderId, bool served) async {
    final order = _orders.firstWhere((o) => o.id == orderId);
    order.isServed = served;
  }

  @override
  Future<void> setPrepTime(String orderId, int minutes) async {
    final order = _orders.firstWhere((o) => o.id == orderId);
    if (order.isServed) return;
    order.prepMinutes = minutes.clamp(1, 180);
    order.prepStartedAt = DateTime.now();
  }
}
