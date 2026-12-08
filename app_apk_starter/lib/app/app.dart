import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/onboarding/presentation/pages/welcome_page.dart';
import '../shell/home_shell.dart';

class FastOrderApp extends StatelessWidget {
  const FastOrderApp({super.key, this.initialTable});

  /// When set (e.g. web `?table=3` from QR), opens customer home directly.
  final int? initialTable;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fast Order',
      theme: AppTheme.dark(),
      home: initialTable != null ? const HomeShell() : const WelcomePage(),
    );
  }
}

