import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../payments/payment_config.dart';
import 'supabase_config.dart';
import 'supabase_connection_status.dart';

/// Initializes Supabase and exposes connection status for the UI.
class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  SupabaseConnectionStatus status = SupabaseConnectionStatus.notConfigured;
  String message = 'Supabase not configured';

  bool get isInitialized => status.isReady;

  SupabaseClient? get client =>
      status.isReady ? Supabase.instance.client : null;

  /// Load `.env`, initialize SDK, and probe `health_check` if present.
  Future<void> initialize() async {
    await _loadEnv();

    if (!SupabaseConfig.isConfigured) {
      status = SupabaseConnectionStatus.notConfigured;
      message =
          'Add SUPABASE_URL and SUPABASE_ANON_KEY to app_apk_starter/.env '
          '(copy from .env.example)';
      debugPrint('[Supabase] $message');
      return;
    }

    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
        debug: false,
      );
      status = SupabaseConnectionStatus.connected;
      message = 'Supabase is connected';
      debugPrint('[Supabase] $message');
      unawaited(_probeDatabase());
    } catch (error, stack) {
      status = SupabaseConnectionStatus.failed;
      message = error.toString();
      debugPrint('[Supabase] init failed: $error\n$stack');
    }
  }

  Future<void> _loadEnv() async {
    await _loadEnvJsonAsset();
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // .env is optional when using --dart-define or env.json asset.
    }
  }

  Future<void> _loadEnvJsonAsset() async {
    try {
      final raw = await rootBundle.loadString('env.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final values = <String, String>{
        for (final entry in decoded.entries)
          if (entry.value is String) entry.key: entry.value as String,
      };
      SupabaseConfig.applyFromAsset(values);
      PaymentConfig.applyFromAsset(values);
    } catch (_) {
      // env.json asset missing until copied from env.json.example.
    }
  }

  Future<void> _probeDatabase() async {
    final client = Supabase.instance.client;

    try {
      await client.from('health_check').select('id').limit(1).maybeSingle();
      status = SupabaseConnectionStatus.connected;
      message = 'Supabase is connected';
      debugPrint('[Supabase] $message');
    } on PostgrestException catch (error) {
      final code = error.code ?? '';
      final hint = error.message;
      if (code == 'PGRST205' ||
          hint.contains('does not exist') ||
          hint.contains('Could not find the table')) {
        status = SupabaseConnectionStatus.connected;
        message =
            'Connected to Supabase (optional: run supabase/migrations/001_health_check.sql)';
        debugPrint('[Supabase] $message');
        return;
      }
      status = SupabaseConnectionStatus.connectedWithWarnings;
      message = 'API connected. DB: $hint';
      debugPrint('[Supabase] $message');
    }
  }
}
