import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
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
        title: Text(
          'Owner',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: (_) => const WelcomePage()),
                (_) => false,
              );
            },
            child: Text(
              'Switch role',
              style: GoogleFonts.poppins(
                color: AppColors.brandOrange,
                fontWeight: FontWeight.w500,
              ),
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
                'Dashboard',
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Manage your business from here. Connect orders and menu when you are ready.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.6),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              _StatRow(
                children: [
                  _StatTile(
                    label: 'Paid today',
                    value: '${bills.paidTodayCount}',
                    icon: Icons.receipt_long_rounded,
                    color: AppColors.brandOrange,
                    onTap: openPaidBills,
                  ),
                  _StatTile(
                    label: 'Pending',
                    value: '${bills.unpaidCount}',
                    icon: Icons.schedule_rounded,
                    color: const Color(0xFF6C5CE7),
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
                badge: orders.pendingCount > 0 ? '${orders.pendingCount}' : null,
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
                badge: bills.unseenPaidCount > 0 ? '${bills.unseenPaidCount}' : null,
                onTap: openPaidBills,
              ),
              const SizedBox(height: 12),
              _OwnerSectionCard(
                icon: Icons.analytics_outlined,
                title: 'Insights',
                subtitle: 'Sales and peak hours (coming soon)',
                onTap: () {},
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
        color: const Color(0xFF1A1822),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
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
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.5),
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
      color: const Color(0xFF1A1822),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: AppColors.brandOrange.withValues(alpha: 0.12),
                  ),
                  child: Icon(icon, color: AppColors.brandOrange, size: 24),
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
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                if (badge != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.accentRed,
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
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
