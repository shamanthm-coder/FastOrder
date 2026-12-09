import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads Supabase credentials from `--dart-define`, bundled `env.json`, or `.env`.
class SupabaseConfig {
  const SupabaseConfig._();

  static final Map<String, String> _fromAsset = {};

  // `String.fromEnvironment` only works as a const call with a literal key
  // (a runtime key throws on web and is empty in AOT release builds).
  static const Map<String, String> _fromDefine = {
    'SUPABASE_URL': String.fromEnvironment('SUPABASE_URL'),
    'SUPABASE_ANON_KEY': String.fromEnvironment('SUPABASE_ANON_KEY'),
  };

  static void applyFromAsset(Map<String, String> values) {
    _fromAsset
      ..clear()
      ..addAll(values);
  }

  static String get url => _read('SUPABASE_URL');

  static String get anonKey => _read('SUPABASE_ANON_KEY');

  static bool get isConfigured {
    if (url.isEmpty || anonKey.isEmpty) return false;
    if (url.contains('YOUR_PROJECT') || anonKey.contains('your_anon')) {
      return false;
    }
    return Uri.tryParse(url)?.hasScheme == true;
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
