import 'package:flutter/foundation.dart';

import '../../../bill/domain/entities/bill_line.dart';
import '../../domain/entities/table_order.dart';

class OrdersController extends ChangeNotifier {
  static const tableCount = 13;

  int _orderIdSeq = 1;
  final List<TableOrder> _orders = [];

  int get pendingCount => _orders.where((o) => !o.isServed).length;

  List<TableOrder> get orders => List.unmodifiable(_orders);

  List<TableOrder> ordersForTable(int tableNumber) {
    return _orders
        .where((o) => o.tableNumber == tableNumber)
        .toList(growable: false)
      ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
  }

  int pendingForTable(int tableNumber) {
    return _orders.where((o) => o.tableNumber == tableNumber && !o.isServed).length;
  }

  bool tableHasOrders(int tableNumber) {
    return _orders.any((o) => o.tableNumber == tableNumber);
  }

  void placeOrder({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> lines,
  }) {
    if (lines.isEmpty) return;
    _orders.insert(
      0,
      TableOrder(
        id: '${_orderIdSeq++}',
        tableNumber: tableNumber,
        orderNumber: orderNumber,
        lines: List<BillLine>.from(lines),
        placedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void setServed(String orderId, bool served) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    order.isServed = served;
    notifyListeners();
  }

  void setPrepTime(String orderId, int minutes) {
    final order = _orders.firstWhere((o) => o.id == orderId);
    if (order.isServed) return;
    order.prepMinutes = minutes.clamp(1, 180);
    order.prepStartedAt = DateTime.now();
    notifyListeners();
  }
}
