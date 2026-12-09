import '../domain/entities/food_category.dart';
import '../domain/entities/food_item.dart';
import '../domain/entities/price_option.dart';

String _slug(String name) {
  final lower = name.toLowerCase().trim();
  final cleaned = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  return cleaned.replaceAll(RegExp(r'^_+|_+$'), '');
}

/// Veg dishes listed under sections that are otherwise non-veg.
const Set<String> _vegItemsInNonVegSections = {
  'Tomato Soup',
  'Veg Soup',
  'Veg Hot & Sour Soup',
  'Veg Clear Soup',
  'Ragi Mudde',
};

FoodCategory _categoryFor(String section, String itemName) {
  if (_vegItemsInNonVegSections.contains(itemName)) return FoodCategory.veg;
  if (section == 'Cold Beverages') return FoodCategory.beverages;
  if (section == 'Veg Starters' ||
      section == 'Veg Items' ||
      section == 'Veg Rice' ||
      section == 'Tandoori Roti Items' ||
      section == 'Starters') {
    return FoodCategory.veg;
  }
  return FoodCategory.nonVeg;
}

String _imageForIndex(int index) {
  const assets = <String>[
    'assets/images/foods/burger.jpg',
    'assets/images/foods/biryani.jpg',
    'assets/images/foods/salad.jpg',
    'assets/images/foods/coffee.jpg',
  ];
  return assets[index % assets.length];
}

int _parseAmount(String s) {
  final normalized = s.replaceAll('₹', '').replaceAll(',', '').trim();
  return int.parse(normalized);
}

PriceOption _parsePrice(String? label, Object? value) {
  final raw = value?.toString().trim() ?? '';
  if (raw.isEmpty) return PriceOption(label: label ?? '', amount: 0);
  if (raw.toLowerCase() == 'seasonal') {
    return PriceOption(label: label ?? '', displayText: 'Seasonal');
  }
  return PriceOption(label: label ?? '', amount: _parseAmount(raw));
}

List<PriceOption> _parsePriceOptions(Map<String, Object?> item) {
  if (item.containsKey('price')) {
    return <PriceOption>[_parsePrice('', item['price'])];
  }
  final out = <PriceOption>[];
  for (final key in const ['plate', 'half', 'full']) {
    if (item.containsKey(key)) out.add(_parsePrice(key, item[key]));
  }
  return out;
}

const List<Map<String, Object?>> _sections = <Map<String, Object?>>[
  {
    'name': 'Soups',
    'items': <Map<String, Object?>>[
      {'kn': 'ಚಿಕನ್ ಸೂಪ್', 'en': 'Chicken Soup', 'price': '₹140'},
      {'kn': 'ಟೊಮ್ಯಾಟೊ ಸೂಪ್', 'en': 'Tomato Soup', 'price': '₹120'},
      {'kn': 'ಮಟನ್ ಸೂಪ್', 'en': 'Mutton Soup', 'price': '₹155'},
      {'kn': 'ವೆಜ್ ಸೂಪ್', 'en': 'Veg Soup', 'price': '₹125'},
      {'kn': 'ವೆಜ್ ಹಾಟ್ & ಸವರ್ ಸೂಪ್', 'en': 'Veg Hot & Sour Soup', 'price': '₹125'},
      {'kn': 'ವೆಜ್ ಕ್ಲಿಯರ್ ಸೂಪ್', 'en': 'Veg Clear Soup', 'price': '₹125'},
      {'kn': 'ಚಿಕನ್ ಮಶ್ರೂಮ್ ಸೂಪ್', 'en': 'Chicken Mushroom Soup', 'price': '₹155'},
      {'kn': 'ಚಿಕನ್ ಮಂಚೌ ಸೂಪ್', 'en': 'Chicken Manchow Soup', 'price': '₹155'},
      {'kn': 'ಚಿಕನ್ ಹಾಟ್ & ಸವರ್ ಸೂಪ್', 'en': 'Chicken Hot & Sour Soup', 'price': '₹155'},
      {'kn': 'ಚಿಕನ್ ಕ್ಲಿಯರ್ ಸೂಪ್', 'en': 'Chicken Clear Soup', 'price': '₹140'},
      {'kn': 'ಚಿಕನ್ ಪೆಪ್ಪರ್ ಲೆಮನ್ ಸೂಪ್', 'en': 'Chicken Pepper Lemon Soup', 'price': '₹140'},
    ],
  },
  {
    'name': 'Veg Starters',
    'items': <Map<String, Object?>>[
      {'kn': 'ಸಲಾಡ್', 'en': 'Salad', 'plate': '₹100'},
      {'kn': 'ಗೋಬಿ ಮಂಚೂರಿಯನ್', 'en': 'Gobi Manchurian', 'plate': '₹150', 'half': '₹280', 'full': '₹520'},
      {'kn': 'ಗೋಬಿ ಚಿಲ್ಲಿ', 'en': 'Gobi Chilly', 'plate': '₹150', 'half': '₹280', 'full': '₹520'},
      {'kn': 'ಗೋಬಿ 65', 'en': 'Gobi 65', 'plate': '₹150', 'half': '₹280', 'full': '₹520'},
      {'kn': 'ಗೋಬಿ ಗುಂಟೂರ್', 'en': 'Gobi Guntur', 'plate': '₹150', 'half': '₹280', 'full': '₹520'},
      {'kn': 'ಗೋಬಿ ಕಸ್ತೂರಿ', 'en': 'Gobi Kasthuri', 'plate': '₹150', 'half': '₹280', 'full': '₹520'},
      {'kn': 'ಗೋಬಿ ಲೆಮನ್', 'en': 'Gobi Lemon', 'plate': '₹150', 'half': '₹280', 'full': '₹520'},
      {'kn': 'ಗೋಬಿ ಪೆಪ್ಪರ್ ಡ್ರೈ', 'en': 'Gobi Pepper Dry', 'plate': '₹150', 'half': '₹280', 'full': '₹520'},
      {'kn': 'ಪನೀರ್ ಚಿಲ್ಲಿ', 'en': 'Paneer Chilly', 'plate': '₹180', 'half': '₹340', 'full': '₹680'},
      {'kn': 'ಪನೀರ್ ಮಂಚೂರಿಯನ್', 'en': 'Paneer Manchurian', 'plate': '₹180', 'half': '₹340', 'full': '₹680'},
      {'kn': 'ಪನೀರ್ 65', 'en': 'Paneer 65', 'plate': '₹180', 'half': '₹340', 'full': '₹680'},
      {'kn': 'ಪನೀರ್ ಲೆಮನ್', 'en': 'Paneer Lemon', 'plate': '₹180', 'half': '₹340', 'full': '₹680'},
      {'kn': 'ಪನೀರ್ ಪಕೋಡಾ', 'en': 'Paneer Pakoda', 'plate': '₹180', 'half': '₹340', 'full': '₹680'},
      {'kn': 'ಪನೀರ್ ಗುಂಟೂರ್', 'en': 'Paneer Guntur', 'plate': '₹180', 'half': '₹340', 'full': '₹680'},
    ],
  },
  {
    'name': 'Starters',
    'items': <Map<String, Object?>>[
      {'kn': 'ಕ್ಯಾಪ್ಸಿಕಂ ರಿಂಗ್', 'en': 'Capsicum Ring', 'plate': '₹140', 'half': '₹250', 'full': '₹480'},
      {'kn': 'ಕ್ಯಾಪ್ಸಿಕಂ ಬಜ್ಜಿ', 'en': 'Capsicum Bajji', 'plate': '₹140', 'half': '₹250', 'full': '₹480'},
      {'kn': 'ಗೋಡಂಬಿ ಫ್ರೈ', 'en': 'Cashews Fry', 'plate': '₹300', 'half': '₹580', 'full': '₹1150'},
      {'kn': 'ಗೋಡಂಬಿ ಪೆಪ್ಪರ್ ಡ್ರೈ', 'en': 'Cashews Pepper Dry', 'plate': '₹300', 'half': '₹580', 'full': '₹1150'},
      {'kn': 'ಫಿಂಗರ್ ಚಿಪ್ಸ್', 'en': 'Finger Chips', 'plate': '₹140', 'half': '₹250', 'full': '₹480'},
    ],
  },
  {
    'name': 'Non Veg Starters',
    'items': <Map<String, Object?>>[
      {'kn': 'ಚಿಲ್ಲಿ ಚಿಕನ್', 'en': 'Chilly Chicken', 'plate': '₹190', 'half': '₹360', 'full': '₹700'},
      {'kn': 'ಚಿಕನ್ ಕಬಾಬ್', 'en': 'Chicken Kabab', 'plate': '₹180', 'half': '₹340', 'full': '₹690'},
      {'kn': 'ಲೆಮನ್ ಚಿಕನ್', 'en': 'Lemon Chicken', 'plate': '₹200', 'half': '₹380', 'full': '₹750'},
      {'kn': 'ಲೆಮನ್ ಚಿಕನ್ (ಬಿಎಲ್)', 'en': 'Lemon Chicken (BL)', 'plate': '₹230', 'half': '₹460', 'full': '₹870'},
      {'kn': 'ಪೆಪ್ಪರ್ ಚಿಕನ್', 'en': 'Pepper Chicken', 'plate': '₹200', 'half': '₹380', 'full': '₹750'},
      {'kn': 'ಪುದಿನ ಚಿಕನ್', 'en': 'Pudina Chicken', 'plate': '₹200', 'half': '₹380', 'full': '₹750'},
      {'kn': 'ಚಿಕನ್ 65', 'en': 'Chicken 65', 'plate': '₹190', 'half': '₹360', 'full': '₹700'},
      {'kn': 'ಗುಂಟೂರ್ ಚಿಕನ್', 'en': 'Guntur Chicken', 'plate': '₹190', 'half': '₹360', 'full': '₹700'},
      {'kn': 'ಚಿಕನ್ ಮಂಚೂರಿಯನ್', 'en': 'Chicken Manchurian', 'plate': '₹190', 'half': '₹360', 'full': '₹700'},
      {'kn': 'ಆಂಧ್ರ ಚಿಲ್ಲಿ', 'en': 'Andhra Chilly', 'plate': '₹190', 'half': '₹360', 'full': '₹700'},
      {'kn': 'ಹೈದರಾಬಾದ್ ಚಿಕನ್', 'en': 'Hyderabad Chicken', 'plate': '₹190', 'half': '₹360', 'full': '₹700'},
      {'kn': 'ಚಿಕನ್ ಫ್ರೈ', 'en': 'Chicken Fry', 'plate': '₹190', 'half': '₹360', 'full': '₹700'},
      {'kn': 'ಕಸ್ತೂರಿ ಚಿಕನ್', 'en': 'Kasthuri Chicken', 'plate': '₹240', 'half': '₹460', 'full': '₹840'},
      {'kn': 'ಚಿಕನ್ ಲಾಲಿಪಾಪ್', 'en': 'Chicken Lollipop', 'plate': '₹190', 'half': '₹360', 'full': '₹720'},
      {'kn': 'ಚೈನೀಸ್ ಲಾಲಿಪಾಪ್', 'en': 'Chinese Lollipop', 'plate': '₹240', 'half': '₹640', 'full': '₹920'},
      {'kn': 'ಗಾರ್ಲಿಕ್ ಚಿಕನ್', 'en': 'Garlic Chicken', 'plate': '₹200', 'half': '₹380', 'full': '₹750'},
      {'kn': 'ಜಿಂಜರ್ ಚಿಕನ್', 'en': 'Ginger Chicken', 'plate': '₹200', 'half': '₹380', 'full': '₹750'},
      {'kn': 'ಫ್ರೆಂಚ್ ಚಿಕನ್', 'en': 'French Chicken', 'plate': '₹230', 'half': '₹440', 'full': '₹890'},
      {'kn': 'ಡ್ರಾಗನ್ ಚಿಕನ್', 'en': 'Dragon Chicken', 'plate': '₹300', 'half': '₹580', 'full': '₹1150'},
      {'kn': 'ನಾಟಿ ಕೋಳಿ ಫ್ರೈ', 'en': 'Naati Koli Fry', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ನಾಟಿ ಕೋಳಿ ಪೆಪ್ಪರ್ ಡ್ರೈ', 'en': 'Naatikoli Pepper Dry', 'plate': '₹210', 'half': '₹400', 'full': '₹780'},
    ],
  },
  {
    'name': 'Mutton Items',
    'items': <Map<String, Object?>>[
      {'kn': 'ಮಟನ್ ಮಸಾಲಾ', 'en': 'Mutton Masala', 'plate': '₹270', 'half': '₹520', 'full': '₹1040'},
      {'kn': 'ಟೆಲೆಮಾಂಸ ಮಸಾಲಾ', 'en': 'Telemamsa Masala', 'plate': '₹210', 'half': '₹400', 'full': '₹800'},
      {'kn': 'ಬೋಟಿ ಮಸಾಲಾ', 'en': 'Boti Masala', 'plate': '₹210', 'half': '₹400', 'full': '₹800'},
      {'kn': 'ಮಟನ್ ಕೊಲ್ಹಾಪುರಿ', 'en': 'Mutton Kolhapuri', 'plate': '₹280', 'half': '₹540', 'full': '₹1080'},
      {'kn': 'ಮಟನ್ ಚಿಲ್ಲಿ ಮಸಾಲಾ', 'en': 'Mutton Chilli Masala', 'plate': '₹280', 'half': '₹540', 'full': '₹1080'},
      {'kn': 'ಮಟನ್ ಗುಂಟೂರ್ ಮಸಾಲಾ', 'en': 'Mutton Guntur Masala', 'plate': '₹280', 'half': '₹540', 'full': '₹1080'},
      {'kn': 'ಮಟನ್ ಹೈದರಾಬಾದಿ', 'en': 'Mutton Hydrabadi', 'plate': '₹280', 'half': '₹540', 'full': '₹1080'},
    ],
  },
  {
    'name': 'Mutton Dry',
    'items': <Map<String, Object?>>[
      {'kn': 'ಮಟನ್ ಪೆಪ್ಪರ್ ಡ್ರೈ', 'en': 'Mutton Pepper Dry', 'plate': '₹270', 'half': '₹520', 'full': '₹1040'},
      {'kn': 'ಮಟನ್ ಚಿಲ್ಲಿ', 'en': 'Mutton Chilly', 'plate': '₹270', 'half': '₹520', 'full': '₹1040'},
      {'kn': 'ಮಟನ್ ಮಂಚೂರ್', 'en': 'Mutton Manchur', 'plate': '₹270', 'half': '₹520', 'full': '₹1040'},
      {'kn': 'ಮಟನ್ ಗುಂಟೂರ್', 'en': 'Mutton Guntur', 'plate': '₹270', 'half': '₹520', 'full': '₹1040'},
      {'kn': 'ಮಟನ್ ಫ್ರೈ', 'en': 'Mutton Fry', 'plate': '₹300', 'half': '₹580', 'full': '₹1140'},
      {'kn': 'ಮಟನ್ ಕಸ್ತೂರಿ', 'en': 'Mutton Kashuri', 'plate': '₹300', 'half': '₹580', 'full': '₹1140'},
      {'kn': 'ಮಟನ್ ಸುಕ್ಕಾ', 'en': 'Mutton Sukka', 'plate': '₹300', 'half': '₹580', 'full': '₹1140'},
      {'kn': 'ಬೋಟಿ ಫ್ರೈ', 'en': 'Boti Fry', 'plate': '₹220', 'half': '₹420', 'full': '₹820'},
      {'kn': 'ಎಗ್ ಬೋಟಿ ಫ್ರೈ', 'en': 'Egg Boti Fry', 'plate': '₹240', 'half': '₹460', 'full': '₹900'},
      {'kn': 'ಹೆಡ್ ಮಟನ್ ಫ್ರೈ', 'en': 'Head Mutton Fry', 'plate': '₹230', 'half': '₹440', 'full': '₹860'},
    ],
  },
  {
    'name': 'Chicken Masala Items',
    'items': <Map<String, Object?>>[
      {'kn': 'ಚಿಕನ್ ಮಸಾಲಾ', 'en': 'Chicken Masala', 'plate': '₹190', 'half': '₹360', 'full': '₹700'},
      {'kn': 'ನಾಟಿ ಕೋಳಿ ಮಸಾಲಾ', 'en': 'Naati Koli Masala', 'plate': '₹220', 'half': '₹420', 'full': '₹820'},
      {'kn': 'ಚಿಕನ್ ಹೈದರಾಬಾದಿ ಮಸಾಲಾ', 'en': 'Chicken Hyderabadi Masala', 'plate': '₹220', 'half': '₹420', 'full': '₹820'},
      {'kn': 'ಬಟರ್ ಚಿಕನ್ ಮಸಾಲಾ', 'en': 'Butter Chicken Masala', 'plate': '₹220', 'half': '₹420', 'full': '₹820'},
      {'kn': 'ಚಿಕನ್ ಕೊಲ್ಹಾಪುರಿ', 'en': 'Chicken Kolhapuri', 'plate': '₹220', 'half': '₹420', 'full': '₹820'},
      {'kn': 'ಗುಂಟೂರ್ ಚಿಕನ್ ಮಸಾಲಾ', 'en': 'Guntur Chicken Masala', 'plate': '₹220', 'half': '₹420', 'full': '₹820'},
      {'kn': 'ಚಿಕನ್ ಕಡಾಯಿ', 'en': 'Chicken Kadai', 'plate': '₹220', 'half': '₹420', 'full': '₹820'},
    ],
  },
  {
    'name': 'Veg Items',
    'items': <Map<String, Object?>>[
      {'kn': 'ದಾಲ್ ಫ್ರೈ', 'en': 'Dal Fry', 'plate': '₹150', 'half': '₹280', 'full': '₹540'},
      {'kn': 'ದಾಲ್ ತಡ್ಕಾ', 'en': 'Dal Tadka', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ದಾಲ್ ಕೊಲ್ಹಾಪುರಿ', 'en': 'Dal Kolhapuri', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ವೆಜ್ ಕರ್ರಿ', 'en': 'Veg Curry', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ವೆಜ್ ಕಡಾಯಿ', 'en': 'Veg Kadai', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಕ್ಯಾಪ್ಸಿಕಂ ಮಸಾಲಾ', 'en': 'Capsicum Masala', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಟೊಮ್ಯಾಟೊ ಮಸಾಲಾ', 'en': 'Tomato Masala', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಪಾಲಕ್ ಮಸಾಲಾ', 'en': 'Palak Masala', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಪಾಲಕ್ ಪನೀರ್', 'en': 'Palak Paneer', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಪನೀರ್ ಬಟರ್ ಮಸಾಲಾ', 'en': 'Paneer Butter Masala', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಪನೀರ್ ಕೊಲ್ಹಾಪುರಿ', 'en': 'Paneer Kolhapuri', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಪನೀರ್ ಹೈದರಾಬಾದಿ', 'en': 'Paneer Hydrabadi', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಮಶ್ರೂಮ್ ಮಸಾಲಾ', 'en': 'Mushroom Masala', 'plate': '₹150', 'half': '₹280', 'full': '₹540'},
      {'kn': 'ಮಶ್ರೂಮ್ ಕಡಾಯಿ', 'en': 'Mushroom Kadai', 'plate': '₹150', 'half': '₹280', 'full': '₹540'},
      {'kn': 'ಮಶ್ರೂಮ್ ಹೈದರಾಬಾದಿ', 'en': 'Mushroom Hydrabadi', 'plate': '₹150', 'half': '₹280', 'full': '₹540'},
      {'kn': 'ಪನೀರ್ ಕಡಾಯಿ', 'en': 'Paneer Kadai', 'plate': '₹170', 'half': '₹320', 'full': '₹620'},
    ],
  },
  {
    'name': 'Tandoori Roti Items',
    'items': <Map<String, Object?>>[
      {'kn': 'ತಂದೂರಿ ರೋಟಿ', 'en': 'Tandoori Roti', 'price': '₹35'},
      {'kn': 'ಬಟರ್ ರೋಟಿ', 'en': 'Butter Roti', 'price': '₹40'},
      {'kn': 'ಪ್ಲೇನ್ ಕುಲ್ಚಾ', 'en': 'Plain Kulcha', 'price': '₹40'},
      {'kn': 'ಬಟರ್ ಕುಲ್ಚಾ', 'en': 'Butter Kulcha', 'price': '₹45'},
      {'kn': 'ಪ್ಲೇನ್ ನಾನ್', 'en': 'Plain Naan', 'price': '₹50'},
      {'kn': 'ಬಟರ್ ನಾನ್', 'en': 'Butter Naan', 'price': '₹55'},
      {'kn': 'ತಂದೂರಿ ಪರೋಟಾ', 'en': 'Tandoori Parota', 'price': '₹50'},
      {'kn': 'ಗಾರ್ಲಿಕ್ ನಾನ್', 'en': 'Garlic Naan', 'price': '₹65'},
    ],
  },
  {
    'name': 'Gojannakki Items',
    'items': <Map<String, Object?>>[
      {'kn': 'ಗೋಜನಕ್ಕಿ ಪೆಪ್ಪರ್ ಡ್ರೈ', 'en': 'Gojannakki Pepper Dry', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ 65', 'en': 'Gojannakki 65', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ಮಂಚೂರಿಯನ್', 'en': 'Gojannakki Manchurian', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ಘೀ ರೋಸ್ಟ್', 'en': 'Gojannakki Ghee Roast', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ಹೈದರಾಬಾದಿ', 'en': 'Gojannakki Hydrabadi', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ಕಸ್ತೂರಿ', 'en': 'Gojannakki Kasturi', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ಮಸಾಲಾ', 'en': 'Gojannakki Masala', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ಫ್ರೈ', 'en': 'Gojannakki Fry', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ತಂದೂರಿ', 'en': 'Gojannakki Tandoori', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ಚಿಲ್ಲಿ', 'en': 'Gojannakki Chilli', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ಕಬಾಬ್', 'en': 'Gojannakki Kabab', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
      {'kn': 'ಗೋಜನಕ್ಕಿ ಗುಂಟೂರ್', 'en': 'Gojannakki Guntur', 'plate': '₹200', 'half': '₹380', 'full': '₹760'},
    ],
  },
  {
    'name': 'Veg Rice',
    'items': <Map<String, Object?>>[
      {'kn': 'ಪನೀರ್ ಫ್ರೈಡ್ ರೈಸ್', 'en': 'Paneer Fried Rice', 'price': '₹190'},
      {'kn': 'ವೆಜ್ ಫ್ರೈಡ್ ರೈಸ್', 'en': 'Veg Fried Rice', 'price': '₹140'},
      {'kn': 'ಜೀರಾ ರೈಸ್', 'en': 'Jeera Rice', 'price': '₹140'},
      {'kn': 'ಘೀ ರೈಸ್', 'en': 'Ghee Rice', 'price': '₹150'},
      {'kn': 'ಲೆಮನ್ ರೈಸ್', 'en': 'Lemon Rice', 'price': '₹140'},
      {'kn': 'ಟೊಮ್ಯಾಟೊ ರೈಸ್', 'en': 'Tomato Rice', 'price': '₹140'},
      {'kn': 'ಪುದಿನ ರೈಸ್', 'en': 'Pudina Rice', 'price': '₹160'},
      {'kn': 'ಮಶ್ರೂಮ್ ಫ್ರೈಡ್ ರೈಸ್', 'en': 'Mushroom Fried Rice', 'price': '₹170'},
      {'kn': 'ಮಶ್ರೂಮ್ ಬಿರಿಯಾನಿ', 'en': 'Mushroom Biryani', 'price': '₹170'},
      {'kn': 'ವೆಜ್ ಬಿರಿಯಾನಿ', 'en': 'Veg Biryani', 'price': '₹160'},
      {'kn': 'ಪಾಲಕ್ ರೈಸ್', 'en': 'Palak Rice', 'price': '₹160'},
      {'kn': 'ದಾಲ್ ರೈಸ್', 'en': 'Dal Rice', 'price': '₹150'},
      {'kn': 'ಮೊಸರು ಅನ್ನ', 'en': 'Curd Rice', 'price': '₹130'},
      {'kn': 'ಬಿಳಿ ಅನ್ನ', 'en': 'White Rice', 'price': '₹70'},
      {'kn': 'ಅರ್ಧ ಬಿಳಿ ಅನ್ನ', 'en': 'Half White Rice', 'price': '₹50'},
    ],
  },
  {
    'name': 'Tandoori Items',
    'items': <Map<String, Object?>>[
      {'kn': 'ತಂದೂರಿ ಚಿಕನ್', 'en': 'Tandoori Chicken', 'plate': '₹260', 'half': '₹500'},
      {'kn': 'ತಂದೂರಿ ಕಬಾಬ್', 'en': 'Tandoori Kabab', 'plate': '₹190', 'half': '₹360', 'full': '₹720'},
      {'kn': 'ತಂದೂರಿ ಕಲ್ಮಿ', 'en': 'Tandoori Kalmi', 'price': '₹120'},
      {'kn': 'ತಂದೂರಿ ಟಿಕ್ಕಾ', 'en': 'Tandoori Tikka', 'plate': '₹220', 'half': '₹420', 'full': '₹840'},
      {'kn': 'ಕಸ್ತೂರಿ ಕಬಾಬ್', 'en': 'Kasthuri Kabab', 'plate': '₹190', 'half': '₹360', 'full': '₹720'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ತಂದೂರಿ', 'en': 'Prawns Tandoori', 'plate': '₹270', 'half': '₹520', 'full': '₹1040'},
      {'kn': 'ಫಿಶ್ ಟಿಕ್ಕಾ', 'en': 'Fish Tikka', 'plate': '₹270', 'half': '₹520', 'full': '₹1040'},
    ],
  },
  {
    'name': 'Non Veg Rice',
    'items': <Map<String, Object?>>[
      {'kn': 'ಎಗ್ ಫ್ರೈಡ್ ರೈಸ್', 'en': 'Egg Fried Rice', 'price': '₹150'},
      {'kn': 'ಚಿಕನ್ ಬಿರಿಯಾನಿ', 'en': 'Chicken Biryani', 'price': '₹200'},
      {'kn': 'ಚಿಕನ್ ಫ್ರೈಡ್ ರೈಸ್', 'en': 'Chicken Fried Rice', 'price': '₹180'},
      {'kn': 'ಮಟನ್ ಬಿರಿಯಾನಿ', 'en': 'Mutton Biryani', 'price': '₹290'},
      {'kn': 'ಮಟನ್ ಫ್ರೈಡ್ ರೈಸ್', 'en': 'Mutton Fried Rice', 'price': '₹280'},
      {'kn': 'ಎಗ್ ಬಿರಿಯಾನಿ', 'en': 'Egg Biryani', 'price': '₹170'},
      {'kn': 'ನಾಟಿ ಕೋಳಿ ಬಿರಿಯಾನಿ', 'en': 'Naati Koli Biryani', 'price': '₹230'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ಬಿರಿಯಾನಿ', 'en': 'Prawns Biryani', 'price': '₹280'},
      {'kn': 'ಬಿರಿಯಾನಿ ರೈಸ್', 'en': 'Biryani Rice', 'price': '₹150'},
    ],
  },
  {
    'name': 'Fish Items',
    'items': <Map<String, Object?>>[
      {'kn': 'ಫಿಶ್ ಮಂಚೂರಿಯನ್', 'en': 'Fish Manchurian', 'price': 'Seasonal'},
      {'kn': 'ಫಿಶ್ ಪೆಪ್ಪರ್ ಡ್ರೈ', 'en': 'Fish Pepper Dry', 'price': 'Seasonal'},
      {'kn': 'ಫಿಶ್ ಗುಂಟೂರ್', 'en': 'Fish Guntur', 'price': 'Seasonal'},
      {'kn': 'ಗಾರ್ಲಿಕ್ ಫಿಶ್', 'en': 'Garlic Fish', 'price': 'Seasonal'},
      {'kn': 'ಜಿಂಜರ್ ಫಿಶ್', 'en': 'Ginger Fish', 'price': 'Seasonal'},
      {'kn': 'ಫಿಶ್ ಫ್ರೈ', 'en': 'Fish Fry', 'price': 'Seasonal'},
      {'kn': 'ಫಿಶ್ ಕಸ್ತೂರಿ', 'en': 'Fish Kasthuri', 'price': 'Seasonal'},
      {'kn': 'ಫಿಶ್ 65', 'en': 'Fish 65', 'price': 'Seasonal'},
      {'kn': 'ಬಾಂಗ್ಡಾ ಫ್ರೈ / ರವಾ ಫ್ರೈ', 'en': 'Bangda Fry / Rava Fry', 'price': 'Seasonal'},
      {'kn': 'ಕಟ್ಲಾ ಫ್ರೈ', 'en': 'Catla Fry', 'price': 'Seasonal'},
      {'kn': 'ಬೋನ್ಲೆಸ್ ಫಿಶ್ ಕಬಾಬ್', 'en': 'Fish Kabab Boneless', 'price': 'Seasonal'},
      {'kn': 'ಫಿಶ್ ಹೆಡ್', 'en': 'Fish Head', 'price': 'Seasonal'},
      {'kn': 'ಫಿಶ್ ಮಸಾಲಾ', 'en': 'Fish Masala', 'price': 'Seasonal'},
      {'kn': 'ಫಿಶ್ ಚಿಲ್ಲಿ', 'en': 'Fish Chilly', 'price': 'Seasonal'},
    ],
  },
  {
    'name': 'Prawns Items',
    'items': <Map<String, Object?>>[
      {'kn': 'ಪ್ರಾನ್ಸ್ ಫ್ರೈ', 'en': 'Prawns Fry', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ಚಿಲ್ಲಿ', 'en': 'Prawns Chilly', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ಮಂಚೂರಿಯನ್', 'en': 'Prawns Manchurian', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ಪೆಪ್ಪರ್ ಡ್ರೈ', 'en': 'Prawns Pepper Dry', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ಗುಂಟೂರ್', 'en': 'Prawns Guntur', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ಗಾರ್ಲಿಕ್', 'en': 'Prawns Garlic', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
      {'kn': 'ಜಿಂಜರ್ ಪ್ರಾನ್ಸ್', 'en': 'Ginger Prawns', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ಕಸ್ತೂರಿ', 'en': 'Prawns Kasthuri', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ಮಸಾಲಾ', 'en': 'Prawns Masala', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
      {'kn': 'ಪ್ರಾನ್ಸ್ ಲೆಮನ್', 'en': 'Prawns Lemon', 'plate': '₹270', 'half': '₹520', 'full': '₹1020'},
    ],
  },
  {
    'name': 'House Special',
    'items': <Map<String, Object?>>[
      {'kn': 'ಹೈದರಾಬಾದ್ ಸ್ಪೆಷಲ್ ಚಿಕನ್', 'en': 'Hyderabad Special Chicken', 'price': '₹430'},
      {'kn': 'ಚಿಕನ್ ಘೀ ರೋಸ್ಟ್', 'en': 'Chicken Ghee Roast', 'price': '₹380'},
      {'kn': 'ಮಟನ್ ಘೀ ರೋಸ್ಟ್', 'en': 'Mutton Ghee Roast', 'price': '₹480'},
      {'kn': 'ಮಟನ್ ಸ್ಪೆಷಲ್', 'en': 'Mutton Special', 'price': '₹430'},
      {'kn': 'ರಾಗಿ ಮುದ್ದೆ', 'en': 'Ragi Mudde', 'price': '₹30'},
    ],
  },
  {
    'name': 'Egg Items',
    'items': <Map<String, Object?>>[
      {'kn': 'ಎಗ್ 65', 'en': 'Egg 65', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಗುಂಟೂರ್', 'en': 'Egg Guntur', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಲೆಮನ್', 'en': 'Egg Lemon', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಮಂಚೂರಿಯನ್', 'en': 'Egg Manchurian', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಪೆಪ್ಪರ್ ಡ್ರೈ', 'en': 'Egg Pepper Dry', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಮಸಾಲಾ', 'en': 'Egg Masala', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಕೀಮಾ', 'en': 'Egg Kheema', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಮೂಗ್ಲೆ', 'en': 'Egg Moogle', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಚಿಲ್ಲಿ', 'en': 'Egg Chilly', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಹೈದರಾಬಾದಿ ಮಸಾಲಾ', 'en': 'Egg Hydrabadi Masala', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಕೊಲ್ಹಾಪುರಿ', 'en': 'Egg Kolhapuri', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಚಿಲ್ಲಿ ಮಸಾಲಾ', 'en': 'Egg Chilli Masala', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಗುಂಟೂರ್ ಚಿಕನ್ ಮಸಾಲಾ', 'en': 'Egg Guntur CKN Masala', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಹೈದರಾಬಾದಿ', 'en': 'Egg Hydrabadi', 'plate': '₹160', 'half': '₹300', 'full': '₹580'},
      {'kn': 'ಎಗ್ ಬುರ್ಜಿ', 'en': 'Egg Burji', 'price': '₹110'},
      {'kn': 'ಬಾಯಿಲ್ಡ್ ಎಗ್', 'en': 'Boiled Egg', 'price': '₹25'},
      {'kn': 'ಒಮ್ಲೆಟ್', 'en': 'Omlet', 'price': '₹90'},
      {'kn': 'ಹಾಫ್ ಬಾಯಿಲ್ಡ್', 'en': 'Half Boiled', 'price': '₹55'},
      {'kn': 'ಎಗ್ ಕಸ್ತೂರಿ', 'en': 'Egg Kasthuri', 'plate': '₹170', 'half': '₹320', 'full': '₹610'},
    ],
  },
  {
    'name': 'Cold Beverages',
    'items': <Map<String, Object?>>[
      {'kn': 'ಕೂಲ್ ಡ್ರಿಂಕ್ಸ್ 300 ಮಿ.ಲೀ', 'en': 'Cool Drinks 300ml', 'price': '₹25'},
      {'kn': 'ಕೂಲ್ ಡ್ರಿಂಕ್ಸ್ 750 ಮಿ.ಲೀ', 'en': 'Cool Drinks 750ml', 'price': '₹50'},
      {'kn': 'ಕೂಲ್ ಡ್ರಿಂಕ್ಸ್ 2 ಲೀಟರ್', 'en': 'Cool Drinks 2L', 'price': '₹100'},
      {'kn': 'ಸೋಡಾ 300 ಮಿ.ಲೀ', 'en': 'Soda 300ml', 'price': '₹15'},
      {'kn': 'ಕಲ್ಲಂಗಡಿ ಜ್ಯೂಸ್', 'en': 'Watermelon Juice', 'price': '₹50'},
      {'kn': 'ಪಪ್ಪಾಯಿ ಜ್ಯೂಸ್', 'en': 'Papaya Juice', 'price': '₹60'},
      {'kn': 'ಅನಾನಸ್ ಜ್ಯೂಸ್', 'en': 'Pineapple Juice', 'price': '₹70'},
      {'kn': 'ಸೋಡಾ 750 ಮಿ.ಲೀ', 'en': 'Soda 750ml', 'price': '₹30'},
      {'kn': 'ಮಜ್ಜಿಗೆ', 'en': 'Butter Milk', 'price': '₹25'},
      {'kn': 'ಲಸ್ಸಿ', 'en': 'Lassi', 'price': '₹50'},
      {'kn': 'ಲೆಮನ್ ಜ್ಯೂಸ್', 'en': 'Lemon Juice', 'price': '₹40'},
      {'kn': 'ಲೆಮನ್ ಸೋಡಾ', 'en': 'Lemon Soda', 'price': '₹50'},
      {'kn': 'ಮೊಸರು', 'en': 'Curd', 'price': '₹20'},
      {'kn': 'ಗ್ಲಾಸ್', 'en': 'Glass', 'price': '₹5'},
      {'kn': 'ನೀರು ಅರ್ಧ ಲೀಟರ್', 'en': 'Water Half Ltr', 'price': '₹15'},
      {'kn': 'ನೀರು 1 ಲೀಟರ್', 'en': 'Water 1L', 'price': '₹25'},
      {'kn': 'ನೀರು 2 ಲೀಟರ್', 'en': 'Water 2L', 'price': '₹45'},
    ],
  },
];

List<FoodItem> buildRestaurantMenu() {
  final out = <FoodItem>[];
  var index = 0;

  for (final section in _sections) {
    final sectionName = section['name']! as String;
    final items = section['items']! as List<Map<String, Object?>>;

    for (final item in items) {
      final englishName = item['en']!.toString();
      final category = _categoryFor(sectionName, englishName);
      out.add(
        FoodItem(
          id: _slug('${sectionName}_$englishName'),
          name: englishName,
          kannadaName: item['kn']!.toString(),
          menuSection: sectionName,
          category: category,
          priceOptions: _parsePriceOptions(item),
          assetImage: _imageForIndex(index),
          description: sectionName,
        ),
      );
      index++;
    }
  }

  return out;
}

