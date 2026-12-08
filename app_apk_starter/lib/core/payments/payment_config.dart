import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

enum PaymentMode {
  razorpay,
  fake,
}

/// Reads payment credentials from `--dart-define`, bundled `env.json`, or `.env`.
class PaymentConfig {
  const PaymentConfig._();

  static final Map<String, String> _fromAsset = {};

  static void applyFromAsset(Map<String, String> values) {
    _fromAsset
      ..clear()
      ..addAll(values);
  }

  /// `razorpay` or `fake`
  static PaymentMode get mode {
    final raw = _read('PAYMENT_MODE').toLowerCase();
    if (raw == 'razorpay') return PaymentMode.razorpay;
    return PaymentMode.fake;
  }

  /// Razorpay Key ID (test/live). Example: `rzp_test_...`
  static String get razorpayKeyId => _read('RAZORPAY_KEY_ID');

  static String get merchantName => _read('PAYMENT_MERCHANT_NAME');

  static String get supportEmail => _read('PAYMENT_SUPPORT_EMAIL');

  static String get supportPhone => _read('PAYMENT_SUPPORT_PHONE');

  static bool get isRazorpayConfigured {
    final key = razorpayKeyId.trim();
    if (key.isEmpty) return false;
    if (key.contains('YOUR_') || key.contains('your_')) return false;
    return key.startsWith('rzp_');
  }

  /// Use instant fake checkout (dev/demo) instead of Razorpay.
  static bool get useFakeGateway {
    if (kIsWeb) return true;
    if (mode == PaymentMode.fake) return true;
    if (!isRazorpayConfigured) return true;
    if (kDebugMode) return true;
    return false;
  }

  static String _read(String key) {
    final fromDefine = String.fromEnvironment(key);
    if (fromDefine.isNotEmpty) return fromDefine;
    final fromAsset = _fromAsset[key]?.trim() ?? '';
    if (fromAsset.isNotEmpty) return fromAsset;
    if (dotenv.isInitialized) {
      return dotenv.env[key]?.trim() ?? '';
    }
    return '';
  }
}

