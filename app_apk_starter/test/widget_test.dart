// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:fast_order/core/theme/app_theme.dart';
import 'package:fast_order/features/onboarding/presentation/pages/welcome_page.dart';

void main() {
  testWidgets('Welcome screen shows roles', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const WelcomePage(),
      ),
    );
    expect(find.text('Fast Order'), findsOneWidget);
    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Owner'), findsOneWidget);
  });
}
