import 'package:flutter/foundation.dart';

import '../../../bill/domain/entities/bill.dart';
import '../../../bill/domain/entities/bill_line.dart';
import '../../../menu/domain/entities/food_item.dart';

class CartController extends ChangeNotifier {
  final Map<String, int> _qty = {};
  final Map<String, String> _customizations = {};
  Bill? _bill;
  int _orderSeq = 1000;

  Map<String, int> get quantities => Map.unmodifiable(_qty);
  Bill? get bill => _bill;

  int get totalItemCount =>
      _qty.values.fold<int>(0, (sum, qty) => sum + qty);

  String? customizationFor(String cartKey) => _customizations[cartKey];

  /// Unique cart key when customization note is provided.
  static String storageKey(String baseCartKey, String? customization) {
    final note = customization?.trim() ?? '';
    if (note.isEmpty) return baseCartKey;
    return '$baseCartKey|note|$note';
  }

  void add(
    String baseCartKey, {
    int amount = 1,
    String? customization,
  }) {
    final key = storageKey(baseCartKey, customization);
    _qty[key] = (_qty[key] ?? 0) + amount;
    if ((_qty[key] ?? 0) <= 0) {
      _qty.remove(key);
      _customizations.remove(key);
    } else {
      final note = customization?.trim() ?? '';
      if (note.isNotEmpty) _customizations[key] = note;
    }
    notifyListeners();
  }

  void remove(String cartKey) {
    _qty.remove(cartKey);
    _customizations.remove(cartKey);
    notifyListeners();
  }

  /// Creates or appends to current bill, then clears cart.
  void orderNow(List<FoodItem> items) {
    final byId = {for (final it in items) it.id: it};
    final merged = <String, BillLine>{
      for (final l in (_bill?.lines ?? const <BillLine>[])) l.id: l,
    };

    for (final e in _qty.entries) {
      final foodId = FoodItem.foodIdFromCartKey(e.key);
      final item = byId[foodId];
      if (item == null) continue;
      final variant = FoodItem.variantFromCartKey(e.key);
      final option = item.optionForVariant(variant);
      if (option == null || !option.isOrderable) continue;

      final prev = merged[e.key];
      merged[e.key] = BillLine(
        id: e.key,
        name: item.lineNameFor(variant),
        qty: (prev?.qty ?? 0) + e.value,
        unitPrice: option.amount!,
        customization: _customizations[e.key],
      );
    }

    final lines = merged.values.toList()..sort((a, b) => a.name.compareTo(b.name));
    _bill = Bill(orderNumber: _bill?.orderNumber ?? ++_orderSeq, lines: lines);
    _qty.clear();
    _customizations.clear();
    notifyListeners();
  }

  void payBill() {
    _bill = null;
    _qty.clear();
    _customizations.clear();
    notifyListeners();
  }

  void clearSession() {
    _bill = null;
    _qty.clear();
    _customizations.clear();
    notifyListeners();
  }

  void restoreBill(Bill bill) {
    _bill = bill;
    _qty.clear();
    _customizations.clear();
    notifyListeners();
  }
}
