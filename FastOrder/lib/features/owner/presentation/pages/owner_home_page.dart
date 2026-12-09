import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../bill/presentation/state/bills_scope.dart';
import '../../../onboarding/presentation/pages/welcome_page.dart';
import '../../../orders/presentation/state/orders_scope.dart';
import '../pages/owner_menu_page.dart';
import '../pages/owner_orders_page.dart';
import '../pages/owner_paid_bills_page.dart';
import '../pages/owner_pending_bills_page.dart';
import '../state/owner_menu_scope.dart';

class OwnerHomePage extends StatelessWidget {
  const OwnerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = OrdersScope.of(context);
    final bills = BillsScope.of(context);

    void openPaidBills() {
      bills.markPaidBillsAsViewed();
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => OwnerPaidBillsPage(bills: bills),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const CustomerWordmark(),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Switch role',
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: (_) => const WelcomePage()),
                (_) => false,
              );
            },
            icon: const Icon(
              Icons.swap_horiz_rounded,
              color: CustomerTheme.orange,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([orders, bills]),
        builder: (context, _) {
          return AppAsyncBody(
            loading: orders.isLoading || bills.isLoading,
            message: 'Loading dashboard…',
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(
                  'Owner dashboard',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: CustomerTheme.ink,
                  ),
                ),
                const SizedBox(height: 24),
                _StatRow(
                  children: [
                    _StatTile(
                      label: 'Paid today',
                      value: '${bills.paidTodayCount}',
                      icon: Icons.receipt_long_rounded,
                      color: CustomerTheme.orange,
                      onTap: openPaidBills,
                    ),
                    _StatTile(
                      label: 'Pending',
                      value: '${bills.unpaidCount}',
                      icon: Icons.schedule_rounded,
                      color: CustomerTheme.orange,
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const OwnerPendingBillsPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _OwnerSectionCard(
                  icon: Icons.restaurant_rounded,
                  title: 'Menu & pricing',
                  subtitle: 'Update items, photos, and prices',
                  onTap: () {
                    final menu = OwnerMenuScope.of(context);
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => OwnerMenuPage(controller: menu),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _OwnerSectionCard(
                  icon: Icons.list_alt_rounded,
                  title: 'Orders',
                  subtitle: '13 tables · kitchen orders to serve',
                  badge: orders.pendingCount > 0
                      ? '${orders.pendingCount}'
                      : null,
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const OwnerOrdersPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _OwnerSectionCard(
                  icon: Icons.payments_outlined,
                  title: 'Pending bills',
                  subtitle: 'Bills yet to be paid by customers',
                  badge: bills.unpaidCount > 0 ? '${bills.unpaidCount}' : null,
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const OwnerPendingBillsPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _OwnerSectionCard(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Paid bills today',
                  subtitle: 'View completed payments and receipts',
                  badge: bills.unseenPaidCount > 0
                      ? '${bills.unseenPaidCount}'
                      : null,
                  onTap: openPaidBills,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          Expanded(child: children[i]),
          if (i < children.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: CustomerTheme.paper,
        border: Border.all(color: CustomerTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: CustomerTheme.ink,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: CustomerTheme.muted,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return SizedBox(width: double.infinity, child: tile);
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(width: double.infinity, child: tile),
    );
  }
}

class _OwnerSectionCard extends StatelessWidget {
  const _OwnerSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CustomerTheme.paper,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: CustomerTheme.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: CustomerTheme.orange.withValues(alpha: 0.12),
                  ),
                  child: Icon(icon, color: CustomerTheme.orange, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: CustomerTheme.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: CustomerTheme.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (badge != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: CustomerTheme.orange,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Icon(Icons.chevron_right_rounded, color: CustomerTheme.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
