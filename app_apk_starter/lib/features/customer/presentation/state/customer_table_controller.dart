import 'package:flutter/foundation.dart';

import '../../../orders/presentation/state/orders_controller.dart';

class CustomerTableController extends ChangeNotifier {
  int? _tableNumber;

  int? get tableNumber => _tableNumber;

  bool get hasTable => _tableNumber != null;

  void selectTable(int tableNumber) {
    assert(tableNumber >= 1 && tableNumber <= OrdersController.tableCount);
    _tableNumber = tableNumber;
    notifyListeners();
  }

  void clear() {
    _tableNumber = null;
    notifyListeners();
  }
}
