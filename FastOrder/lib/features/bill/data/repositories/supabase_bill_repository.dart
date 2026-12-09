import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/bill_line.dart';
import '../../domain/entities/table_bill_record.dart';
import '../../domain/repositories/bill_repository.dart';
import '../mappers/bill_mapper.dart';

typedef BillsSnapshot = ({List<TableBillRecord> unpaid, List<TableBillRecord> paid});

class SupabaseBillRepository implements BillRepository {
  SupabaseBillRepository(this._client);

  final SupabaseClient _client;
  RealtimeChannel? _channel;
  final _stream = StreamController<BillsSnapshot>.broadcast();
  BillsSnapshot? _cache;
  Timer? _emitDebounce;

  static const _billSelect = '*, bill_lines(*)';

  @override
  Future<List<TableBillRecord>> fetchUnpaid() async {
    final snap = await _snapshot();
    return snap.unpaid;
  }

  @override
  Future<List<TableBillRecord>> fetchPaid() async {
    final snap = await _snapshot();
    return snap.paid;
  }

  @override
  Stream<BillsSnapshot> watchBills() async* {
    yield await _snapshot();
    await _ensureChannel();
    yield* _stream.stream;
  }

  @override
  Future<void> addLines({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> newLines,
  }) async {
    if (newLines.isEmpty) return;

    final existingRows = await _client
        .from('table_bills')
        .select('id')
        .eq('table_number', tableNumber)
        .eq('is_paid', false)
        .limit(1);

    if ((existingRows as List).isNotEmpty) {
      final billId = existingRows.first['id'] as String;
      await _client.from('table_bills').update({
        'order_number': orderNumber,
      }).eq('id', billId);

      final currentLines = await _client
          .from('bill_lines')
          .select()
          .eq('bill_id', billId);
      final merged = <String, BillLine>{
        for (final row in currentLines as List)
          (row['line_key'] as String): BillMapper.lineFromRow(
            Map<String, dynamic>.from(row as Map),
          ),
      };
      for (final line in newLines) {
        final prev = merged[line.id];
        merged[line.id] = BillLine(
          id: line.id,
          name: line.name,
          qty: (prev?.qty ?? 0) + line.qty,
          unitPrice: line.unitPrice,
          customization: line.customization ?? prev?.customization,
        );
      }
      await _client.from('bill_lines').delete().eq('bill_id', billId);
      await _client.from('bill_lines').insert([
        for (final line in merged.values) BillMapper.lineToRow(billId, line),
      ]);
      _cache = null;
      await _emitNow();
      return;
    }

    final billRow = await _client
        .from('table_bills')
        .insert(
          BillMapper.billToRow(
            tableNumber: tableNumber,
            orderNumber: orderNumber,
          ),
        )
        .select()
        .single();
    final billId = billRow['id'] as String;
    await _client.from('bill_lines').insert([
      for (final line in newLines) BillMapper.lineToRow(billId, line),
    ]);
    _cache = null;
    await _emitNow();
  }

  @override
  Future<TableBillRecord?> markPaid(int tableNumber) async {
    final rows = await _client
        .from('table_bills')
        .select('id')
        .eq('table_number', tableNumber)
        .eq('is_paid', false)
        .limit(1);
    if ((rows as List).isEmpty) return null;

    final billId = rows.first['id'] as String;
    final paidAt = DateTime.now().toUtc().toIso8601String();
    await _client.from('table_bills').update({
      'is_paid': true,
      'paid_at': paidAt,
    }).eq('id', billId);

    _cache = null;
    final snap = await _snapshot();
    for (final bill in snap.paid) {
      if (bill.id == billId) return bill;
    }
    return null;
  }

  @override
  Future<void> updateUnpaidBill(String billId, List<BillLine> lines) async {
    await _client.from('bill_lines').delete().eq('bill_id', billId);
    if (lines.isNotEmpty) {
      await _client.from('bill_lines').insert([
        for (final line in lines) BillMapper.lineToRow(billId, line),
      ]);
    }
    _cache = null;
    await _emitNow();
  }

  Future<BillsSnapshot> _snapshot() async {
    if (_cache != null) return _cache!;
    _cache = await _loadFromNetwork();
    return _cache!;
  }

  Future<BillsSnapshot> _loadFromNetwork() async {
    final rows = await _client
        .from('table_bills')
        .select(_billSelect)
        .order('created_at', ascending: false);
    final unpaid = <TableBillRecord>[];
    final paid = <TableBillRecord>[];
    for (final row in rows as List) {
      final bill = BillMapper.fromRow(Map<String, dynamic>.from(row as Map));
      if (bill.isPaid) {
        paid.add(bill);
      } else {
        unpaid.add(bill);
      }
    }
    paid.sort((a, b) => (b.paidAt ?? b.createdAt).compareTo(a.paidAt ?? a.createdAt));
    return (unpaid: unpaid, paid: paid);
  }

  Future<void> _ensureChannel() async {
    if (_channel != null) return;
    _channel = _client
        .channel('public:bills')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'table_bills',
          callback: (_) => _scheduleEmit(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'bill_lines',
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
      if (!_stream.isClosed) _stream.add(_cache!);
    } catch (error, stack) {
      debugPrint('[Bills] refresh failed: $error\n$stack');
    }
  }

  void dispose() {
    _emitDebounce?.cancel();
    _channel?.unsubscribe();
    _stream.close();
  }
}

class InMemoryBillRepository implements BillRepository {
  final List<TableBillRecord> _unpaid = [];
  final List<TableBillRecord> _paid = [];
  int _seq = 1;

  @override
  Future<List<TableBillRecord>> fetchUnpaid() async =>
      List<TableBillRecord>.from(_unpaid);

  @override
  Future<List<TableBillRecord>> fetchPaid() async =>
      List<TableBillRecord>.from(_paid);

  @override
  Stream<BillsSnapshot> watchBills() => Stream.fromFuture(_snapshot());

  Future<BillsSnapshot> _snapshot() async => (
        unpaid: await fetchUnpaid(),
        paid: await fetchPaid(),
      );

  @override
  Future<void> addLines({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> newLines,
  }) async {
    if (newLines.isEmpty) return;
    TableBillRecord? existing;
    for (final bill in _unpaid) {
      if (bill.tableNumber == tableNumber) {
        existing = bill;
        break;
      }
    }
    if (existing != null) {
      final merged = <String, BillLine>{
        for (final line in existing.lines) line.id: line,
      };
      for (final line in newLines) {
        final prev = merged[line.id];
        merged[line.id] = BillLine(
          id: line.id,
          name: line.name,
          qty: (prev?.qty ?? 0) + line.qty,
          unitPrice: line.unitPrice,
          customization: line.customization ?? prev?.customization,
        );
      }
      existing.lines = merged.values.toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      existing.orderNumber = orderNumber;
      return;
    }
    _unpaid.add(
      TableBillRecord(
        id: '${_seq++}',
        tableNumber: tableNumber,
        orderNumber: orderNumber,
        lines: List<BillLine>.from(newLines),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<TableBillRecord?> markPaid(int tableNumber) async {
    final index = _unpaid.indexWhere((b) => b.tableNumber == tableNumber);
    if (index < 0) return null;
    final bill = _unpaid.removeAt(index);
    bill.isPaid = true;
    bill.paidAt = DateTime.now();
    _paid.insert(0, bill);
    return bill;
  }

  @override
  Future<void> updateUnpaidBill(String billId, List<BillLine> lines) async {
    for (final bill in _unpaid) {
      if (bill.id == billId) {
        bill.lines = List<BillLine>.from(lines);
        return;
      }
    }
  }
}
