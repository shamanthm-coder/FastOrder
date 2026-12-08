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
    this.isAvailable = true,
    this.stockRemaining = 99,
    this.availableAt,
  });

  final String id;
  final String name;
  final String kannadaName;
  final String menuSection;
  final FoodCategory category;
  final List<PriceOption> priceOptions;
  final String assetImage;
  final String description;
  final bool isAvailable;
  final int stockRemaining;
  final DateTime? availableAt;

  /// True when the item can be ordered right now (respects schedule).
  bool get isOrderableNow {
    if (!isAvailable) return false;
    final at = availableAt;
    if (at == null) return true;
    return !at.isAfter(DateTime.now());
  }

  bool get isScheduled =>
      availableAt != null && availableAt!.isAfter(DateTime.now());

  Duration? get timeUntilAvailable {
    final at = availableAt;
    if (at == null) return null;
    final remaining = at.difference(DateTime.now());
    if (remaining.isNegative) return null;
    return remaining;
  }

  static const availabilityCountdownThreshold = Duration(hours: 2);

  /// Live countdown on customer cards only when within 2 hours of [availableAt].
  bool get shouldShowAvailabilityCountdown {
    final remaining = timeUntilAvailable;
    return isScheduled &&
        remaining != null &&
        remaining <= availabilityCountdownThreshold;
  }

  static String formatAvailableTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  static String formatCountdown(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  FoodItem copyWith({
    String? name,
    String? kannadaName,
    String? menuSection,
    FoodCategory? category,
    List<PriceOption>? priceOptions,
    String? description,
    bool? isAvailable,
    int? stockRemaining,
    DateTime? availableAt,
    bool clearAvailableAt = false,
  }) {
    return FoodItem(
      id: id,
      name: name ?? this.name,
      kannadaName: kannadaName ?? this.kannadaName,
      menuSection: menuSection ?? this.menuSection,
      category: category ?? this.category,
      priceOptions: priceOptions ?? this.priceOptions,
      assetImage: assetImage,
      description: description ?? this.description,
      isAvailable: isAvailable ?? this.isAvailable,
      stockRemaining: stockRemaining ?? this.stockRemaining,
      availableAt: clearAvailableAt ? null : (availableAt ?? this.availableAt),
    );
  }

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
