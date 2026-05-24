import 'package:flutter/foundation.dart';

import '../../../menu/domain/entities/food_category.dart';
import '../../../menu/domain/entities/food_item.dart';
import '../../../menu/domain/entities/price_option.dart';
import '../../domain/entities/owner_menu_line.dart';

class OwnerMenuController extends ChangeNotifier {
  OwnerMenuController(List<FoodItem> catalog) {
    _lines = [
      for (var i = 0; i < catalog.length; i++)
        OwnerMenuLine(
          id: catalog[i].id,
          name: catalog[i].name,
          kannadaName: catalog[i].kannadaName,
          vendor: catalog[i].menuSection,
          assetImage: catalog[i].assetImage,
          description: catalog[i].description,
          category: catalog[i].category,
          price: catalog[i].price,
          isAvailable: true,
          stockRemaining: 12 + (i * 11) % 48,
        ),
    ];
  }

  late final List<OwnerMenuLine> _lines;
  String _searchQuery = '';

  List<OwnerMenuLine> get lines => _lines;

  String get searchQuery => _searchQuery;

  int get totalItems => _lines.length;

  int get availableCount => _lines.where((e) => e.isAvailable).length;

  int get averagePrice {
    if (_lines.isEmpty) return 0;
    final sum = _lines.fold<int>(0, (acc, e) => acc + e.price);
    return (sum / _lines.length).round();
  }

  /// Menu items visible to customers (respects owner availability toggle).
  List<FoodItem> get customerItems {
    return [
      for (final line in _lines)
        if (line.isAvailable)
          FoodItem(
            id: line.id,
            name: line.name,
            kannadaName: line.kannadaName,
            menuSection: line.vendor,
            category: line.category,
            priceOptions: <PriceOption>[PriceOption(label: '', amount: line.price)],
            assetImage: line.assetImage,
            description: line.description,
          ),
    ];
  }

  List<OwnerMenuLine> get filteredLines {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _lines;
    return _lines.where((line) {
      return line.name.toLowerCase().contains(q) ||
          line.vendor.toLowerCase().contains(q) ||
          line.description.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  OwnerMenuLine lineById(String id) => _lines.firstWhere((e) => e.id == id);

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void setPrice(String id, int price) {
    lineById(id).price = price.clamp(0, 999999);
    notifyListeners();
  }

  void setAvailable(String id, bool value) {
    lineById(id).isAvailable = value;
    notifyListeners();
  }

  void setStock(String id, int stock) {
    lineById(id).stockRemaining = stock.clamp(0, 99999);
    notifyListeners();
  }

  void addStock(String id, int delta) {
    final line = lineById(id);
    line.stockRemaining = (line.stockRemaining + delta).clamp(0, 99999);
    notifyListeners();
  }

  void updateLine({
    required String id,
    required String name,
    required String vendor,
    required String description,
    required FoodCategory category,
    required int price,
    required bool isAvailable,
    required int stockRemaining,
  }) {
    final line = lineById(id);
    line.name = name.trim().isEmpty ? line.name : name.trim();
    line.vendor = vendor.trim().isEmpty ? line.vendor : vendor.trim();
    line.description = description.trim();
    line.category = category;
    line.price = price.clamp(0, 999999);
    line.isAvailable = isAvailable;
    line.stockRemaining = stockRemaining.clamp(0, 99999);
    notifyListeners();
  }
}
