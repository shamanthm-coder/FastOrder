import 'food_category.dart';
import 'price_option.dart';

class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.kannadaName,
    required this.menuSection,
    required this.category,
    required this.priceOptions,
    required this.assetImage,
    this.description = '',
  });

  final String id;
  final String name;
  final String kannadaName;
  final String menuSection;
  final FoodCategory category;
  final List<PriceOption> priceOptions;
  final String assetImage;
  final String description;

  /// Section label shown on cards (was `vendor` in the starter app).
  String get vendor => menuSection;

  /// Default list/card price — first orderable option.
  int get price {
    for (final option in priceOptions) {
      if (option.isOrderable) return option.amount!;
    }
    return 0;
  }

  bool get canOrder => priceOptions.any((o) => o.isOrderable);

  String get priceLabel {
    if (!canOrder) {
      return priceOptions.first.displayText ?? 'Ask staff';
    }
    if (priceOptions.length == 1) return '₹$price';
    return 'From ₹$price';
  }

  PriceOption? optionByLabel(String label) {
    for (final o in priceOptions) {
      if (o.label == label) return o;
    }
    return null;
  }

  /// Matches cart variant labels like `Plate` to `plate` price options.
  PriceOption? optionForVariant(String? variant) {
    if (variant == null || variant.isEmpty) {
      for (final o in priceOptions) {
        if (o.isOrderable) return o;
      }
      return priceOptions.isNotEmpty ? priceOptions.first : null;
    }
    final key = variant.toLowerCase();
    for (final o in priceOptions) {
      if (o.label.toLowerCase() == key) return o;
      final display = o.label.isEmpty
          ? 'regular'
          : o.label[0].toUpperCase() + o.label.substring(1);
      if (display.toLowerCase() == key) return o;
    }
    return null;
  }

  static String variantLabelFor(PriceOption option) {
    if (option.label.isEmpty) return '';
    return option.label[0].toUpperCase() + option.label.substring(1);
  }

  int qtyInCart(Map<String, int> quantities) {
    var total = 0;
    for (final entry in quantities.entries) {
      if (foodIdFromCartKey(entry.key) == id) total += entry.value;
    }
    return total;
  }

  String cartKeyFor(String variantLabel) =>
      variantLabel.isEmpty ? id : '$id::$variantLabel';

  static String _baseCartKey(String cartKey) => cartKey.split('|note|').first;

  static String? variantFromCartKey(String cartKey) {
    final base = _baseCartKey(cartKey);
    final i = base.indexOf('::');
    if (i < 0) return null;
    return base.substring(i + 2);
  }

  static String foodIdFromCartKey(String cartKey) {
    final base = _baseCartKey(cartKey);
    final i = base.indexOf('::');
    return i < 0 ? base : base.substring(0, i);
  }

  String lineNameFor(String? variantLabel) {
    if (variantLabel == null || variantLabel.isEmpty) return name;
    return '$name ($variantLabel)';
  }
}
