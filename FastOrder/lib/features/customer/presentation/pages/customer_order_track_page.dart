import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../orders/domain/entities/table_order.dart';
import '../../../orders/presentation/state/orders_scope.dart';

class CustomerOrderTrackPage extends StatefulWidget {
  const CustomerOrderTrackPage({super.key, required this.tableNumber});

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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Track order',
                style: GoogleFonts.poppins(
                  color: CustomerTheme.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Table $tableNumber · Live kitchen updates',
                style: GoogleFonts.poppins(
                  color: CustomerTheme.muted,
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Track order',
            style: GoogleFonts.poppins(
              color: CustomerTheme.ink,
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
                    color: CustomerTheme.muted,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: CustomerTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: CustomerTheme.muted,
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
  const _OrderTrackCard({required this.order, required this.formatDuration});

  final TableOrder order;
  final String Function(Duration) formatDuration;

  @override
  Widget build(BuildContext context) {
    final isPreparing = order.isPreparing;
    final isServed = order.isServed;
    final remaining = order.remaining;

    Color accent;
    String statusLabel;
    IconData statusIcon;

    if (isServed) {
      accent = CustomerTheme.green;
      statusLabel = 'Served';
      statusIcon = Icons.check_circle_rounded;
    } else if (isPreparing) {
      accent = CustomerTheme.orange;
      statusLabel = remaining == Duration.zero ? 'Ready soon' : 'Preparing';
      statusIcon = Icons.soup_kitchen_rounded;
    } else {
      accent = CustomerTheme.orange;
      statusLabel = 'Order received';
      statusIcon = Icons.hourglass_top_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
        color: CustomerTheme.paper,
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
                          color: CustomerTheme.ink,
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
            const SizedBox(height: 18),
            _OrderTimeline(
              activeStep: isServed
                  ? 2
                  : isPreparing
                  ? 1
                  : 0,
              remainingLabel: remaining == null || !isPreparing
                  ? null
                  : remaining == Duration.zero
                  ? 'Ready soon'
                  : 'Estimated time left: ${formatDuration(remaining)}',
            ),
            const Divider(height: 26),
            const Text(
              'Order summary',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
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
                        color: CustomerTheme.muted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        line.name,
                        style: GoogleFonts.poppins(
                          color: CustomerTheme.ink,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Text(
                      '₹${line.subTotal}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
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

class _OrderTimeline extends StatelessWidget {
  const _OrderTimeline({required this.activeStep, this.remainingLabel});

  final int activeStep;
  final String? remainingLabel;

  @override
  Widget build(BuildContext context) {
    const labels = ['Order received', 'Preparing', 'Served'];
    return Column(
      children: [
        for (var step = 0; step < labels.length; step++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Icon(
                    step < activeStep || activeStep == 2 && step == 2
                        ? Icons.check_circle
                        : step == activeStep
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: step <= activeStep
                        ? CustomerTheme.orange
                        : CustomerTheme.border,
                    size: 23,
                  ),
                  if (step < labels.length - 1)
                    Container(
                      width: 2,
                      height: 23,
                      color: step < activeStep
                          ? CustomerTheme.orange
                          : CustomerTheme.border,
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: step == activeStep ? CustomerTheme.sand : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    step == 1 && remainingLabel != null
                        ? '${labels[step]} · $remainingLabel'
                        : labels[step],
                    style: TextStyle(
                      fontWeight: step == activeStep
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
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
            backgroundColor: CustomerTheme.border,
            color: CustomerTheme.orange,
          ),
          Text(
            formatDuration(remaining).split(':').first,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: CustomerTheme.ink,
            ),
          ),
        ],
      ),
    );
  }
}
