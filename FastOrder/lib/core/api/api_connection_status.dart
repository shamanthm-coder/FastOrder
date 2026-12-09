/// Result of AWS Backend startup + `/health` probe.
enum ApiConnectionStatus {
  /// No AWS_API_URL in .env, env.json, or --dart-define.
  notConfigured,

  /// AWS API reachable and healthy.
  connected,

  /// AWS API reachable but returned a warning.
  connectedWithWarnings,

  /// Network or server error during initialize.
  failed,
}

extension ApiConnectionStatusX on ApiConnectionStatus {
  bool get isReady =>
      this == ApiConnectionStatus.connected ||
      this == ApiConnectionStatus.connectedWithWarnings;

  String get label => switch (this) {
        ApiConnectionStatus.notConfigured => 'Not configured',
        ApiConnectionStatus.connected => 'Connected',
        ApiConnectionStatus.connectedWithWarnings => 'Connected (check setup)',
        ApiConnectionStatus.failed => 'Connection failed',
      };
}
