import 'entities/food_item.dart';
import 'entities/menu_section.dart';

/// Picks dishes for featured horizontal rows on the customer home screen.
abstract final class MenuCurations {
  static const _popularNames = <String>{
    'Chicken Biryani',
    'Paneer Butter Masala',
    'Chicken 65',
    'Gobi Manchurian',
    'Mutton Biryani',
    'Hyderabad Special Chicken',
    'Chicken Ghee Roast',
    'Veg Biryani',
  };

  static double rating(FoodItem item) =>
      4.0 + (item.id.hashCode.abs() % 10) / 10;

  static List<FoodItem> popular(List<FoodItem> all) {
    final picked = all.where((it) => _popularNames.contains(it.name)).toList();
    if (picked.length >= 8) return picked.take(10).toList();
    final rest = all.where((it) => !picked.contains(it)).take(10 - picked.length);
    return [...picked, ...rest];
  }

  static List<FoodItem> topRated(List<FoodItem> all) {
    // Avoid sorting the entire catalog on every build; keep only top-10 while scanning.
    final top = <FoodItem>[];
    for (final item in all) {
      final r = rating(item);
      var inserted = false;
      for (var i = 0; i < top.length; i++) {
        if (r > rating(top[i])) {
          top.insert(i, item);
          inserted = true;
          break;
        }
      }
      if (!inserted) {
        top.add(item);
      }
      if (top.length > 10) {
        top.removeLast();
      }
    }
    return top;
  }

  static List<FoodItem> chefSpecial(List<FoodItem> all) {
    final specials = all
        .where((it) => it.menuSection == 'House Special')
        .toList();
    if (specials.isNotEmpty) return specials;
    return all.where((it) => it.price >= 350).take(8).toList();
  }

  static List<FoodItem> quickBites(List<FoodItem> all) {
    return all
        .where((it) => it.canOrder && it.price > 0 && it.price <= 160)
        .take(12)
        .toList();
  }

  static Map<String, List<FoodItem>> groupByMenuSection(List<FoodItem> all) {
    final map = <String, List<FoodItem>>{};
    for (final item in all) {
      map.putIfAbsent(item.menuSection, () => []).add(item);
    }
    final ordered = <String, List<FoodItem>>{};
    for (final name in MenuSection.ordered) {
      if (name == MenuSection.all) continue;
      final items = map[name];
      if (items != null && items.isNotEmpty) ordered[name] = items;
    }
    for (final entry in map.entries) {
      ordered.putIfAbsent(entry.key, () => entry.value);
    }
    return ordered;
  }
}
