import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/api/api_client.dart';
import '../../domain/entities/bill_line.dart';
import '../../domain/entities/table_bill_record.dart';
import '../../domain/repositories/bill_repository.dart';
import '../mappers/bill_mapper.dart';

typedef BillsSnapshot = ({
  List<TableBillRecord> unpaid,
  List<TableBillRecord> paid,
});

class AwsBillRepository implements BillRepository {
  AwsBillRepository(this._client);

  final ApiClient _client;
  final _stream = StreamController<BillsSnapshot>.broadcast();
  BillsSnapshot? _cache;
  Timer? _pollTimer;

  static const _pollInterval = Duration(seconds: 5);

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
    _ensurePolling();
    yield* _stream.stream;
  }

  @override
  Future<void> addLines({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> newLines,
  }) async {
    if (newLines.isEmpty) return;
    await _client.postJson(
      '/bills/lines',
      body: {
        'table_number': tableNumber,
        'order_number': orderNumber,
        'lines': [
          for (final line in newLines) _lineJson(line),
        ],
      },
    );
    _cache = null;
    await _refreshNow();
  }

  @override
  Future<TableBillRecord?> markPaid(int tableNumber) async {
    try {
      final res = await _client.postJson('/bills/table/$tableNumber/pay');
      _cache = null;
      await _refreshNow();
      final raw = res['bill'];
      if (raw is Map) {
        return BillMapper.fromRow(Map<String, dynamic>.from(raw));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> updateUnpaidBill(String billId, List<BillLine> lines) async {
    await _client.putJson(
      '/bills/${Uri.encodeComponent(billId)}/lines',
      body: {
        'lines': [
          for (final line in lines) _lineJson(line),
        ],
      },
    );
    _cache = null;
    await _refreshNow();
  }

  Map<String, dynamic> _lineJson(BillLine line) => {
        'line_key': line.id,
        'name': line.name,
        'qty': line.qty,
        'unit_price': line.unitPrice,
        'customization': line.customization,
      };

  Future<BillsSnapshot> _snapshot() async {
    if (_cache != null) return _cache!;
    _cache = await _loadFromNetwork();
    return _cache!;
  }

  Future<BillsSnapshot> _loadFromNetwork() async {
    final res = await _client.getJson('/bills');
    final unpaidRows = (res['unpaid'] as List?) ?? const [];
    final paidRows = (res['paid'] as List?) ?? const [];
    return (
      unpaid: [
        for (final row in unpaidRows)
          BillMapper.fromRow(Map<String, dynamic>.from(row as Map)),
      ],
      paid: [
        for (final row in paidRows)
          BillMapper.fromRow(Map<String, dynamic>.from(row as Map)),
      ],
    );
  }

  void _ensurePolling() {
    _pollTimer ??= Timer.periodic(_pollInterval, (_) => _refreshNow());
  }

  Future<void> _refreshNow() async {
    try {
      _cache = await _loadFromNetwork();
      if (!_stream.isClosed) _stream.add(_cache!);
    } catch (error, stack) {
      debugPrint('[Bills] AWS refresh failed: $error\n$stack');
    }
  }

  void dispose() {
    _pollTimer?.cancel();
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
