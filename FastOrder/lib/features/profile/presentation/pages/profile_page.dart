import 'package:flutter/material.dart';

import '../../../../core/theme/customer_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.onTrackOrder,
    required this.onViewBills,
    required this.onChangeTable,
    required this.onSwitchRole,
  });

  final VoidCallback onTrackOrder;
  final VoidCallback onViewBills;
  final VoidCallback onChangeTable;
  final VoidCallback onSwitchRole;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          'Profile',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 18),
        const _ProfileTile(
          icon: Icons.person_outline_rounded,
          title: 'Guest',
          subtitle: 'Dine-in customer',
        ),
        const SizedBox(height: 20),
        _ProfileTile(
          icon: Icons.restaurant_menu_rounded,
          title: 'Current order',
          subtitle: 'Track your order at this table',
          onTap: onTrackOrder,
          highlighted: true,
        ),
        _ProfileTile(
          icon: Icons.receipt_long_outlined,
          title: 'Bills and receipts',
          subtitle: 'View your bill and payment history',
          onTap: onViewBills,
        ),
        _ProfileTile(
          icon: Icons.table_restaurant_outlined,
          title: 'Change table',
          subtitle: 'Move to a different table',
          onTap: onChangeTable,
        ),
        TextButton(onPressed: onSwitchRole, child: const Text('Switch role')),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: highlighted ? CustomerTheme.sand : CustomerTheme.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: CustomerTheme.border),
      ),
      child: ListTile(
        leading: Icon(icon, color: CustomerTheme.orange, size: 27),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
