import '../../domain/entities/food_category.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/entities/price_option.dart';

class MenuMapper {
  const MenuMapper._();

  static FoodItem itemFromRow(
    Map<String, dynamic> row, [
    List<Map<String, dynamic>>? optionsOverride,
  ]) {
    final nested = row['price_options'];
    final options = optionsOverride ??
        (nested is List
            ? [
                for (final o in nested)
                  Map<String, dynamic>.from(o as Map),
              ]
            : <Map<String, dynamic>>[]);
    options.sort(
      (a, b) => (a['sort_order'] as int? ?? 0).compareTo(b['sort_order'] as int? ?? 0),
    );
    return FoodItem(
      id: row['id'] as String,
      name: row['name'] as String,
      kannadaName: row['kannada_name'] as String? ?? '',
      menuSection: row['menu_section'] as String,
      category: _categoryFrom(row['category'] as String),
      description: row['description'] as String? ?? '',
      assetImage: row['asset_image'] as String,
      isAvailable: row['is_available'] as bool? ?? true,
      stockRemaining: row['stock_remaining'] as int? ?? 99,
      availableAt: _parseTimestamp(row['available_at']),
      priceOptions: [
        for (final option in options) optionFromRow(option),
      ],
    );
  }

  static PriceOption optionFromRow(Map<String, dynamic> row) {
    return PriceOption(
      label: row['label'] as String? ?? '',
      amount: row['amount'] as int?,
      displayText: row['display_text'] as String?,
    );
  }

  static Map<String, dynamic> itemToRow(FoodItem item, int sortOrder) {
    return {
      'id': item.id,
      'name': item.name,
      'kannada_name': item.kannadaName,
      'menu_section': item.menuSection,
      'category': item.category.name,
      'description': item.description,
      'asset_image': item.assetImage,
      'is_available': item.isAvailable,
      'stock_remaining': item.stockRemaining,
      'available_at': item.availableAt?.toUtc().toIso8601String(),
      'sort_order': sortOrder,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  static Map<String, dynamic> optionToRow(
    String menuItemId,
    PriceOption option,
    int sortOrder,
  ) {
    return {
      'menu_item_id': menuItemId,
      'label': option.label,
      'amount': option.amount,
      'display_text': option.displayText,
      'sort_order': sortOrder,
    };
  }

  static FoodCategory _categoryFrom(String value) {
    return FoodCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => FoodCategory.veg,
    );
  }

  static DateTime? _parseTimestamp(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value.toLocal();
    if (value is String && value.isNotEmpty) {
      return DateTime.parse(value).toLocal();
    }
    return null;
  }
}
