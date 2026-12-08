import 'package:flutter/foundation.dart';

/// Parses `?table=3` from the web URL for QR / link entry.
class TableDeepLink {
  const TableDeepLink._();

  static int? parseTable(Uri uri) {
    if (!kIsWeb) return null;
    final raw = uri.queryParameters['table'];
    if (raw == null || raw.isEmpty) return null;
    final table = int.tryParse(raw);
    if (table == null || table < 1 || table > 99) return null;
    return table;
  }

  static String customerUrl(Uri base, int tableNumber) {
    return base.replace(
      queryParameters: {'table': '$tableNumber'},
      fragment: '',
    ).toString();
  }
}
