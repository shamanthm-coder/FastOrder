import 'package:flutter/foundation.dart';

import '../../domain/entities/bill.dart';
import '../../domain/entities/bill_line.dart';
import '../../domain/entities/table_bill_record.dart';

class BillsController extends ChangeNotifier {
  int _idSeq = 1;
  final List<TableBillRecord> _unpaid = [];
  final List<TableBillRecord> _paid = [];

  int get paidTodayCount => _paid.length;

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

  void addLines({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> newLines,
  }) {
    if (newLines.isEmpty) return;

    final existing = unpaidForTable(tableNumber);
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
    } else {
      _unpaid.add(
        TableBillRecord(
          id: '${_idSeq++}',
          tableNumber: tableNumber,
          orderNumber: orderNumber,
          lines: List<BillLine>.from(newLines),
          createdAt: DateTime.now(),
        ),
      );
    }
    notifyListeners();
  }

  TableBillRecord? markPaid(int tableNumber, {Bill? fallbackBill}) {
    final index = _unpaid.indexWhere((b) => b.tableNumber == tableNumber);
    if (index >= 0) {
      final bill = _unpaid.removeAt(index);
      bill.isPaid = true;
      bill.paidAt = DateTime.now();
      _paid.insert(0, bill);
      notifyListeners();
      return bill;
    }

    if (fallbackBill == null || fallbackBill.lines.isEmpty) return null;

    final record = TableBillRecord(
      id: '${_idSeq++}',
      tableNumber: tableNumber,
      orderNumber: fallbackBill.orderNumber,
      lines: List<BillLine>.from(fallbackBill.lines),
      createdAt: DateTime.now(),
      isPaid: true,
      paidAt: DateTime.now(),
    );
    _paid.insert(0, record);
    notifyListeners();
    return record;
  }
}
