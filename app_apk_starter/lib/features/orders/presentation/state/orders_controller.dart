import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../bill/domain/entities/bill_line.dart';
import '../../domain/entities/table_order.dart';
import '../../domain/repositories/order_repository.dart';

class OrdersController extends ChangeNotifier {
  OrdersController(this._repository) {
    _init();
  }

  static const tableCount = 13;

  final OrderRepository _repository;
  StreamSubscription<List<TableOrder>>? _subscription;

  final List<TableOrder> _orders = [];
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  int get pendingCount => _orders.where((o) => !o.isServed).length;

  List<TableOrder> get orders => List.unmodifiable(_orders);

  List<TableOrder> ordersForTable(int tableNumber) {
    return _orders
        .where((o) => o.tableNumber == tableNumber)
        .toList(growable: false)
      ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
  }

  int pendingForTable(int tableNumber) {
    return _orders
        .where((o) => o.tableNumber == tableNumber && !o.isServed)
        .length;
  }

  bool tableHasOrders(int tableNumber) {
    return _orders.any((o) => o.tableNumber == tableNumber);
  }

  void _init() {
    _subscription = _repository.watchOrders().listen(
      (orders) {
        _orders
          ..clear()
          ..addAll(orders);
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> placeOrder({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> lines,
  }) async {
    await _repository.placeOrder(
      tableNumber: tableNumber,
      orderNumber: orderNumber,
      lines: lines,
    );
  }

  Future<void> setServed(String orderId, bool served) async {
    await _repository.setServed(orderId, served);
  }

  Future<void> setPrepTime(String orderId, int minutes) async {
    await _repository.setPrepTime(orderId, minutes);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
