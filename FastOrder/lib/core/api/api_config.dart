import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads AWS Backend API credentials from `--dart-define`, bundled `env.json`, or `.env`.
class ApiConfig {
  const ApiConfig._();

  static final Map<String, String> _fromAsset = {};

  static void applyFromAsset(Map<String, String> values) {
    _fromAsset
      ..clear()
      ..addAll(values);
  }

  /// AWS API Gateway base URL (e.g. `https://xxxx.execute-api.ap-south-1.amazonaws.com/prod`).
  static String get baseUrl => _read('AWS_API_URL').replaceAll(RegExp(r'/+$'), '');

  /// Optional API key sent as `X-Api-Key` header.
  static String get apiKey => _read('AWS_API_KEY');

  static bool get isConfigured {
    if (baseUrl.isEmpty) return false;
    if (baseUrl.contains('YOUR_API_ID')) return false;
    return Uri.tryParse(baseUrl)?.hasScheme == true;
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
