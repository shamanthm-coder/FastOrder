import 'package:flutter/material.dart';

import '../../../../core/storage/tutorial_prefs.dart';
import '../../../../core/theme/customer_theme.dart';
import 'table_select_page.dart';

class CustomerTutorialPage extends StatefulWidget {
  const CustomerTutorialPage({
    super.key,
    this.afterComplete,
    this.exitToTableSelect = false,
  });

  final VoidCallback? afterComplete;
  final bool exitToTableSelect;

  static Future<void> openIfNeeded(
    BuildContext context, {
    VoidCallback? afterComplete,
    bool exitToTableSelect = false,
  }) async {
    final shown = await TutorialPrefs.isCustomerTutorialShown();
    if (!context.mounted || shown) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => CustomerTutorialPage(
          afterComplete: afterComplete,
          exitToTableSelect: exitToTableSelect,
        ),
      ),
    );
  }

  @override
  State<CustomerTutorialPage> createState() => _CustomerTutorialPageState();
}

class _CustomerTutorialPageState extends State<CustomerTutorialPage> {
  bool _finishing = false;

  Future<void> _finish() async {
    setState(() => _finishing = true);
    await TutorialPrefs.markCustomerTutorialShown();
    if (!mounted) return;
    widget.afterComplete?.call();
    if (widget.exitToTableSelect) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const TableSelectPage()),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: CustomerTheme.data,
      child: Scaffold(
        appBar: AppBar(title: const CustomerWordmark()),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/foods/biryani.jpg',
                height: 188,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 23),
            const Text(
              'Order at your table',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            const _GuideStep(
              Icons.qr_code_scanner_rounded,
              'Scan or select your table',
              'Open a table QR with your camera or choose your table number.',
            ),
            const _GuideStep(
              Icons.restaurant_menu_rounded,
              'Browse the menu',
              'Explore dishes and customize your order.',
            ),
            const _GuideStep(
              Icons.credit_card_rounded,
              'Order and pay',
              'Track your order and pay your bill from the app.',
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: FilledButton(
            onPressed: _finishing ? null : _finish,
            child: const Text('Get started'),
          ),
        ),
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep(this.icon, this.title, this.description);

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: CustomerTheme.sand,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: CustomerTheme.orange),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(description),
    );
  }
}
