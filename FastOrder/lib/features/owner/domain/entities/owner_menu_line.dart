import '../../../menu/domain/entities/food_category.dart';

class OwnerMenuLine {
  OwnerMenuLine({
    required this.id,
    required this.name,
    this.kannadaName = '',
    required this.vendor,
    required this.assetImage,
    required this.description,
    required this.category,
    required this.price,
    required this.isAvailable,
    required this.stockRemaining,
    this.availableAt,
  });

  final String id;
  String name;
  String kannadaName;
  String vendor;
  final String assetImage;
  String description;
  FoodCategory category;
  int price;
  bool isAvailable;
  int stockRemaining;
  DateTime? availableAt;

  bool get isOrderableNow {
    if (!isAvailable) return false;
    final at = availableAt;
    if (at == null) return true;
    return !at.isAfter(DateTime.now());
  }

  bool get isScheduled =>
      availableAt != null && availableAt!.isAfter(DateTime.now());
}
