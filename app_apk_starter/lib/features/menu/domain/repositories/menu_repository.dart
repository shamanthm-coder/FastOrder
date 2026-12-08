import '../entities/food_item.dart';

abstract class MenuRepository {
  Future<List<FoodItem>> fetchMenu({bool includeUnavailable = false});

  Stream<List<FoodItem>> watchMenu({bool includeUnavailable = false});

  Future<int> countItems();

  Future<void> upsertMenuItem(FoodItem item);

  Future<void> seedMenu(List<FoodItem> items);
}
