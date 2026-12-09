import 'package:flutter/material.dart';

import '../../../../core/storage/tutorial_prefs.dart';
import '../../../../core/supabase/widgets/supabase_status_chip.dart';
import '../../../../core/theme/customer_theme.dart';
import '../../../customer/presentation/pages/customer_tutorial_page.dart';
import '../../../customer/presentation/pages/table_select_page.dart';
import '../../../owner/presentation/pages/owner_home_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  Future<void> _openCustomer(BuildContext context) async {
    final shown = await TutorialPrefs.isCustomerTutorialShown();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => shown
            ? const TableSelectPage()
            : const CustomerTutorialPage(exitToTableSelect: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const CustomerWordmark()),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/foods/biryani.jpg',
                    height: 218,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Welcome to FastOrder',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose how you want to use the app.',
                  style: TextStyle(fontSize: 16, color: CustomerTheme.muted),
                ),
                const SizedBox(height: 20),
                _RoleCard(
                  title: 'Customer',
                  subtitle: 'Browse the menu, order, and pay',
                  icon: Icons.restaurant_menu_rounded,
                  onTap: () => _openCustomer(context),
                ),
                const SizedBox(height: 10),
                _RoleCard(
                  title: 'Owner',
                  subtitle: 'Manage your menu, orders, and bills',
                  icon: Icons.storefront_outlined,
                  onTap: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const OwnerHomePage(),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Center(child: SupabaseStatusChip()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CustomerTheme.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: CustomerTheme.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(
          splashColor: CustomerTheme.orange.withValues(alpha: 0.20),
          highlightColor: CustomerTheme.orange.withValues(alpha: 0.12),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          leading: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: CustomerTheme.sand,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: CustomerTheme.orange),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: CustomerTheme.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(color: CustomerTheme.muted),
          ),
          trailing: Icon(Icons.chevron_right_rounded, color: CustomerTheme.ink),
          onTap: onTap,
        ),
      ),
    );
  }
}
