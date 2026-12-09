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

  // `String.fromEnvironment` only works as a const call with a literal key
  // (a runtime key throws on web and is empty in AOT release builds).
  static const Map<String, String> _fromDefine = {
    'PAYMENT_MODE': String.fromEnvironment('PAYMENT_MODE'),
    'RAZORPAY_KEY_ID': String.fromEnvironment('RAZORPAY_KEY_ID'),
    'PAYMENT_MERCHANT_NAME': String.fromEnvironment('PAYMENT_MERCHANT_NAME'),
    'PAYMENT_SUPPORT_EMAIL': String.fromEnvironment('PAYMENT_SUPPORT_EMAIL'),
    'PAYMENT_SUPPORT_PHONE': String.fromEnvironment('PAYMENT_SUPPORT_PHONE'),
  };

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
    final fromDefine = _fromDefine[key] ?? '';
    if (fromDefine.isNotEmpty) return fromDefine;
    final fromAsset = _fromAsset[key]?.trim() ?? '';
    if (fromAsset.isNotEmpty) return fromAsset;
    if (dotenv.isInitialized) {
      return dotenv.env[key]?.trim() ?? '';
    }
    return '';
  }
}

