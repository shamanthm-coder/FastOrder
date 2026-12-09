/// Result of Supabase startup + optional database probe.
enum SupabaseConnectionStatus {
  /// No URL/key in .env or dart-define.
  notConfigured,

  /// SDK initialized; API reachable (session or health table OK).
  connected,

  /// SDK initialized; DB probe failed (table missing, RLS, or network).
  connectedWithWarnings,

  /// Invalid URL/key or network error during initialize.
  failed,
}

extension SupabaseConnectionStatusX on SupabaseConnectionStatus {
  bool get isReady =>
      this == SupabaseConnectionStatus.connected ||
      this == SupabaseConnectionStatus.connectedWithWarnings;

  String get label => switch (this) {
        SupabaseConnectionStatus.notConfigured => 'Not configured',
        SupabaseConnectionStatus.connected => 'Connected',
        SupabaseConnectionStatus.connectedWithWarnings => 'Connected (check setup)',
        SupabaseConnectionStatus.failed => 'Connection failed',
      };
}
