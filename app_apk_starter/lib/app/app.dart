import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/onboarding/presentation/pages/welcome_page.dart';

class FastOrderApp extends StatelessWidget {
  const FastOrderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fast Order',
      theme: AppTheme.dark(),
      home: const WelcomePage(),
    );
  }
}

