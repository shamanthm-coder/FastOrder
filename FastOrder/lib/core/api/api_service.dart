import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../payments/payment_config.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'api_connection_status.dart';

/// Initializes the AWS Backend API client and exposes connection status for the UI.
class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  ApiConnectionStatus status = ApiConnectionStatus.notConfigured;
  String message = 'AWS API not configured';
  ApiClient? _client;

  bool get isInitialized => status.isReady && _client != null;

  ApiClient? get client => isInitialized ? _client : null;

  /// Load `env.json` / `.env`, create client, and probe `/health`.
  Future<void> initialize() async {
    await _loadEnv();

    if (!ApiConfig.isConfigured) {
      status = ApiConnectionStatus.notConfigured;
      message =
          'Add AWS_API_URL to FastOrder/env.json or .env '
          '(copy from env.json.example)';
      debugPrint('[AWS API] $message');
      return;
    }

    _client = ApiClient(
      baseUrl: ApiConfig.baseUrl,
      apiKey: ApiConfig.apiKey,
    );
    status = ApiConnectionStatus.connected;
    message = 'AWS API configured';
    debugPrint('[AWS API] configured: ${ApiConfig.baseUrl}');
    unawaited(_probeHealth());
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
      ApiConfig.applyFromAsset(values);
      PaymentConfig.applyFromAsset(values);
    } catch (_) {
      // env.json asset missing until copied from env.json.example.
    }
  }

  Future<void> _probeHealth() async {
    final c = _client;
    if (c == null) return;
    try {
      final res = await c.getJson('/health');
      if (res['ok'] == true) {
        status = ApiConnectionStatus.connected;
        message = 'AWS Backend connected (${res['driver'] ?? 'aws'})';
      } else {
        status = ApiConnectionStatus.connectedWithWarnings;
        message = 'AWS Backend responded with warnings';
      }
      debugPrint('[AWS API] $message');
    } catch (error) {
      status = ApiConnectionStatus.failed;
      message = 'AWS API unreachable: $error';
      debugPrint('[AWS API] health check failed: $error');
    }
  }
}
