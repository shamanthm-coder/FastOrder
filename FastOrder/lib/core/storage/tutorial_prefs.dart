import 'package:shared_preferences/shared_preferences.dart';

class TutorialPrefs {
  TutorialPrefs._();

  static const _kCustomerTutorialShown = 'customer_tutorial_shown_v1';

  static Future<bool> isCustomerTutorialShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kCustomerTutorialShown) ?? false;
  }

  static Future<void> markCustomerTutorialShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kCustomerTutorialShown, true);
  }
}

