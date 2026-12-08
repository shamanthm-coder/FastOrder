import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../orders/domain/entities/table_order.dart';
import '../../../orders/presentation/state/orders_scope.dart';

class CustomerOrderTrackPage extends StatefulWidget {
  const CustomerOrderTrackPage({
    super.key,
    required this.tableNumber,
  });

  final int? tableNumber;

  @override
  State<CustomerOrderTrackPage> createState() => _CustomerOrderTrackPageState();
}

class _CustomerOrderTrackPageState extends State<CustomerOrderTrackPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) {
      return '${d.inHours}:$m:$s';
    }
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final orders = OrdersScope.of(context);
    final tableNumber = widget.tableNumber;

    return ListenableBuilder(
      listenable: orders,
      builder: (context, _) {
        if (orders.isLoading) {
          return const AppAsyncBody(
            loading: true,
            message: 'Loading your orders…',
            child: SizedBox.shrink(),
          );
        }
        if (tableNumber == null) {
          return _EmptyState(
            title: 'No table selected',
            subtitle: 'Select a table to track your orders',
          );
        }

        final tableOrders = orders.ordersForTable(tableNumber);

        if (tableOrders.isEmpty) {
          return _EmptyState(
            title: 'No orders yet',
            subtitle: 'Place an order from the menu to track it here',
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My orders',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Table $tableNumber · Live kitchen updates',
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.52),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView.separated(
                  itemCount: tableOrders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    return _OrderTrackCard(
                      order: tableOrders[index],
                      formatDuration: _formatDuration,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My orders',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.restaurant_rounded,
                    size: 56,
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderTrackCard extends StatelessWidget {
  const _OrderTrackCard({
    required this.order,
    required this.formatDuration,
  });

  final TableOrder order;
  final String Function(Duration) formatDuration;

  @override
  Widget build(BuildContext context) {
    final isWaiting = order.isWaitingForChef;
    final isPreparing = order.isPreparing;
    final isServed = order.isServed;
    final remaining = order.remaining;

    Color accent;
    String statusLabel;
    IconData statusIcon;

    if (isServed) {
      accent = const Color(0xFF2ECC71);
      statusLabel = 'Served';
      statusIcon = Icons.check_circle_rounded;
    } else if (isPreparing) {
      accent = AppColors.brandOrange;
      statusLabel = remaining == Duration.zero ? 'Ready soon' : 'Preparing';
      statusIcon = Icons.soup_kitchen_rounded;
    } else {
      accent = const Color(0xFF6C5CE7);
      statusLabel = 'Waiting for chef';
      statusIcon = Icons.hourglass_top_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1C24), Color(0xFF15141A)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(statusIcon, color: accent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.orderNumber}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        statusLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isPreparing && remaining != null)
                  _CountdownRing(
                    remaining: remaining,
                    totalMinutes: order.prepMinutes ?? 1,
                    formatDuration: formatDuration,
                  ),
              ],
            ),
            if (isWaiting) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C5CE7).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF6C5CE7).withValues(alpha: 0.28),
                  ),
                ),
                child: Text(
                  'Yet to be taken by the chef',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
            if (isPreparing && remaining != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.brandOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.brandOrange.withValues(alpha: 0.28),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      remaining == Duration.zero ? 'Your order is ready!' : 'Estimated time left',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      remaining == Duration.zero
                          ? '00:00'
                          : formatDuration(remaining),
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandOrange,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            ...order.lines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Text(
                      '${line.qty}×',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        line.name,
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountdownRing extends StatelessWidget {
  const _CountdownRing({
    required this.remaining,
    required this.totalMinutes,
    required this.formatDuration,
  });

  final Duration remaining;
  final int totalMinutes;
  final String Function(Duration) formatDuration;

  @override
  Widget build(BuildContext context) {
    final totalSeconds = totalMinutes * 60;
    final left = remaining.inSeconds.clamp(0, totalSeconds);
    final progress = totalSeconds == 0 ? 0.0 : left / totalSeconds;

    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            color: AppColors.brandOrange,
          ),
          Text(
            formatDuration(remaining).split(':').first,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
