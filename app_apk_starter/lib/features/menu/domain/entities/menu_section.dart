/// Restaurant menu sections in display order.
abstract final class MenuSection {
  static const all = 'All';

  static const ordered = <String>[
    all,
    'Soups',
    'Veg Starters',
    'Starters',
    'Non Veg Starters',
    'Mutton Items',
    'Mutton Dry',
    'Chicken Masala Items',
    'Veg Items',
    'Tandoori Roti Items',
    'Gojannakki Items',
    'Veg Rice',
    'Tandoori Items',
    'Non Veg Rice',
    'Fish Items',
    'Prawns Items',
    'Thotada Mane Special',
    'Egg Items',
    'Cold Beverages',
  ];

  static const kannadaLabels = <String, String>{
    all: 'ಎಲ್ಲಾ',
    'Soups': 'ಸೂಪ್',
    'Veg Starters': 'ವೆಜ್ ಸ್ಟಾರ್ಟರ್',
    'Starters': 'ಸ್ಟಾರ್ಟರ್',
    'Non Veg Starters': 'ನಾನ್ ವೆಜ್ ಸ್ಟಾರ್ಟರ್',
    'Mutton Items': 'ಮಟನ್ ವಿಶೇಷ',
    'Mutton Dry': 'ಮಟನ್ ಡ್ರೈ',
    'Chicken Masala Items': 'ಚಿಕನ್ ಮಸಾಲಾ',
    'Veg Items': 'ವೆಜ್ ವಿಶೇಷ',
    'Tandoori Roti Items': 'ತಂದೂರಿ ರೋಟಿ',
    'Gojannakki Items': 'ಗೋಜನಕ್ಕಿ',
    'Veg Rice': 'ವೆಜ್ ರೈಸ್',
    'Tandoori Items': 'ತಂದೂರಿ',
    'Non Veg Rice': 'ನಾನ್ ವೆಜ್ ರೈಸ್',
    'Fish Items': 'ಫಿಶ್ ವಿಶೇಷ',
    'Prawns Items': 'ಪ್ರಾನ್ಸ್ ವಿಶೇಷ',
    'Thotada Mane Special': 'ತೋಟದ ಮನೆ ಸ್ಪೆಷಲ್',
    'Egg Items': 'ಎಗ್ ವಿಶೇಷ',
    'Cold Beverages': 'ಶೀತಲ ಪಾನೀಯ',
  };

  static String kannadaFor(String section) =>
      kannadaLabels[section] ?? section;
}
