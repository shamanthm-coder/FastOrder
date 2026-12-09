import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/api/api_client.dart';
import '../../../bill/domain/entities/bill_line.dart';
import '../../domain/entities/table_order.dart';
import '../../domain/repositories/order_repository.dart';
import '../mappers/order_mapper.dart';

class AwsOrderRepository implements OrderRepository {
  AwsOrderRepository(this._client);

  final ApiClient _client;
  final _stream = StreamController<List<TableOrder>>.broadcast();
  List<TableOrder>? _cache;
  Timer? _pollTimer;

  static const _pollInterval = Duration(seconds: 5);

  @override
  Future<List<TableOrder>> fetchOrders() async {
    if (_cache != null) return List.unmodifiable(_cache!);
    _cache = await _loadFromNetwork();
    return List.unmodifiable(_cache!);
  }

  @override
  Stream<List<TableOrder>> watchOrders() async* {
    yield await fetchOrders();
    _ensurePolling();
    yield* _stream.stream;
  }

  @override
  Future<void> placeOrder({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> lines,
  }) async {
    if (lines.isEmpty) return;
    await _client.postJson(
      '/orders',
      body: {
        'table_number': tableNumber,
        'order_number': orderNumber,
        'lines': [
          for (final line in lines)
            {
              'line_key': line.id,
              'name': line.name,
              'qty': line.qty,
              'unit_price': line.unitPrice,
              'customization': line.customization,
            },
        ],
      },
    );
    _cache = null;
    await _refreshNow();
  }

  @override
  Future<void> setServed(String orderId, bool served) async {
    await _client.patchJson(
      '/orders/${Uri.encodeComponent(orderId)}/served',
      body: {'is_served': served},
    );
    _patchLocal(orderId, (o) => o.isServed = served);
  }

  @override
  Future<void> setPrepTime(String orderId, int minutes) async {
    final clamped = minutes.clamp(1, 180);
    await _client.patchJson(
      '/orders/${Uri.encodeComponent(orderId)}/prep-time',
      body: {'prep_minutes': clamped},
    );
    final now = DateTime.now();
    _patchLocal(orderId, (o) {
      o.prepMinutes = clamped;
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

  void _ensurePolling() {
    _pollTimer ??= Timer.periodic(_pollInterval, (_) => _refreshNow());
  }

  Future<void> _refreshNow() async {
    try {
      _cache = await _loadFromNetwork();
      if (!_stream.isClosed) _stream.add(List.unmodifiable(_cache!));
    } catch (error, stack) {
      debugPrint('[Orders] AWS refresh failed: $error\n$stack');
    }
  }

  Future<List<TableOrder>> _loadFromNetwork() async {
    final res = await _client.getJson('/orders');
    final rows = (res['orders'] as List?) ?? const [];
    return [
      for (final row in rows)
        OrderMapper.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  }

  void dispose() {
    _pollTimer?.cancel();
    _stream.close();
  }
}

class InMemoryOrderRepository implements OrderRepository {
  final List<TableOrder> _orders = [];
  int _seq = 1;

  @override
  Future<List<TableOrder>> fetchOrders() async => List<TableOrder>.from(_orders);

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
