import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fast_order/app/app.dart';
import 'package:fast_order/core/theme/customer_theme.dart';

void main() {
  testWidgets('Welcome screen shows roles', (WidgetTester tester) async {
    await tester.pumpWidget(const FastOrderApp());
    expect(find.text('FastOrder'), findsOneWidget);
    for (final role in ['Customer', 'Owner']) {
      final title = find.text(role);
      expect(title, findsOneWidget);
      final card = tester.widget<Material>(
        find.ancestor(of: title, matching: find.byType(Material)).first,
      );
      expect(card.color, CustomerTheme.paper);
    }
  });
}
