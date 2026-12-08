import '../../domain/entities/food_item.dart';
import '../restaurant_menu_catalog.dart';

class LocalMenuDatasource {
  const LocalMenuDatasource();

  List<FoodItem> getMenu() => buildRestaurantMenu();
}
