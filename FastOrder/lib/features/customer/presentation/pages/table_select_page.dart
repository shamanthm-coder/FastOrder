import 'package:flutter/material.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../../../shell/home_shell.dart';
import '../../../onboarding/presentation/pages/welcome_page.dart';
import '../../../orders/presentation/state/orders_controller.dart';
import '../state/customer_table_scope.dart';

class TableSelectPage extends StatefulWidget {
  const TableSelectPage({super.key});

  @override
  State<TableSelectPage> createState() => _TableSelectPageState();
}

class _TableSelectPageState extends State<TableSelectPage> {
  int? _selected;

  void _continue() {
    final table = _selected;
    if (table == null) return;
    CustomerTableScope.of(context).selectTable(table);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: CustomerTheme.data,
      child: Scaffold(
        appBar: AppBar(
          title: const CustomerWordmark(),
          leading: BackButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: (_) => const WelcomePage()),
                (_) => false,
              );
            },
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
          children: [
            const Text(
              'Choose your table',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Scan the QR code on your table or select your table number below.',
              style: TextStyle(color: CustomerTheme.muted, fontSize: 16),
            ),
            const SizedBox(height: 24),
            Builder(
              builder: (context) => FilledButton.icon(
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Scan table QR'),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Scan table QR'),
                    content: const Text(
                      'Open your phone’s Camera app, scan the QR code on your table, and tap the link to open your table’s menu in the browser.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Choose manually'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('OR'),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
            ),
            const Text(
              'Select a table number',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 9,
                crossAxisSpacing: 9,
                childAspectRatio: 1.35,
              ),
              itemCount: OrdersController.tableCount,
              itemBuilder: (context, index) {
                final table = index + 1;
                final selected = _selected == table;
                return Semantics(
                  selected: selected,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _selected = table),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: selected
                          ? Colors.white
                          : CustomerTheme.ink,
                      backgroundColor: selected
                          ? CustomerTheme.orange
                          : CustomerTheme.paper,
                      side: BorderSide(
                        color: selected
                            ? CustomerTheme.orange
                            : CustomerTheme.border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    child: Text(table.toString().padLeft(2, '0')),
                  ),
                );
              },
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton(
            onPressed: _selected == null ? null : _continue,
            child: const Text('Continue to menu'),
          ),
        ),
      ),
    );
  }
}
