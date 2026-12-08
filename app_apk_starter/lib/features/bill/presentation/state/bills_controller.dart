import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/bill.dart';
import '../../domain/entities/bill_line.dart';
import '../../domain/entities/table_bill_record.dart';
import '../../domain/repositories/bill_repository.dart';

class BillsController extends ChangeNotifier {
  BillsController(this._repository) {
    _init();
  }

  final BillRepository _repository;
  StreamSubscription<({List<TableBillRecord> unpaid, List<TableBillRecord> paid})>?
      _subscription;

  final List<TableBillRecord> _unpaid = [];
  final List<TableBillRecord> _paid = [];
  final Set<String> _viewedPaidBillIds = {};
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  int get paidTodayCount => _paid.length;

  /// Paid bills not yet opened on the owner paid-bills screen.
  int get unseenPaidCount =>
      _paid.where((b) => !_viewedPaidBillIds.contains(b.id)).length;

  int get unpaidCount => _unpaid.length;

  List<TableBillRecord> get unpaidBills => List.unmodifiable(_unpaid);

  List<TableBillRecord> get paidBills => List.unmodifiable(_paid);

  TableBillRecord? unpaidForTable(int tableNumber) {
    for (final bill in _unpaid) {
      if (bill.tableNumber == tableNumber) return bill;
    }
    return null;
  }

  List<TableBillRecord> paidForTable(int tableNumber) {
    return _paid.where((b) => b.tableNumber == tableNumber).toList(growable: false);
  }

  Bill? unpaidBillForTable(int tableNumber) {
    final record = unpaidForTable(tableNumber);
    if (record == null) return null;
    return Bill(
      orderNumber: record.orderNumber,
      lines: List<BillLine>.from(record.lines),
    );
  }

  void _init() {
    _subscription = _repository.watchBills().listen(
      (snapshot) {
        _unpaid
          ..clear()
          ..addAll(snapshot.unpaid);
        _paid
          ..clear()
          ..addAll(snapshot.paid);
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> addLines({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> newLines,
  }) async {
    await _repository.addLines(
      tableNumber: tableNumber,
      orderNumber: orderNumber,
      newLines: newLines,
    );
  }

  void markPaidBillsAsViewed() {
    var changed = false;
    for (final bill in _paid) {
      if (_viewedPaidBillIds.add(bill.id)) changed = true;
    }
    if (changed) notifyListeners();
  }

  Future<void> updateUnpaidBill(String billId, List<BillLine> lines) async {
    await _repository.updateUnpaidBill(billId, lines);
  }

  Future<TableBillRecord?> markPaid(int tableNumber, {Bill? fallbackBill}) async {
    final paid = await _repository.markPaid(tableNumber);
    if (paid != null) return paid;

    if (fallbackBill == null || fallbackBill.lines.isEmpty) return null;

    await _repository.addLines(
      tableNumber: tableNumber,
      orderNumber: fallbackBill.orderNumber,
      newLines: fallbackBill.lines,
    );
    return _repository.markPaid(tableNumber);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
