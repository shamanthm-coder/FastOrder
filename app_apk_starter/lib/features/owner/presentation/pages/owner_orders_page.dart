import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_mesh_background.dart';
import '../../../orders/domain/entities/table_order.dart';
import '../../../orders/presentation/state/orders_controller.dart';
import '../../../bill/presentation/state/bills_scope.dart';
import 'owner_paid_bills_page.dart';
import '../../../orders/presentation/state/orders_scope.dart';

class OwnerOrdersPage extends StatelessWidget {
  const OwnerOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = OrdersScope.of(context);
    final bills = BillsScope.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Orders',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppMeshBackground(),
          SafeArea(
            child: ListenableBuilder(
              listenable: Listenable.merge([orders, bills]),
              builder: (context, _) {
                return AppAsyncBody(
                  loading: orders.isLoading,
                  message: 'Loading orders…',
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatChip(
                              label: 'Kitchen pending',
                              value: '${orders.pendingCount}',
                              color: AppColors.brandOrange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatChip(
                              label: 'Paid today',
                              value: '${bills.paidTodayCount}',
                              color: const Color(0xFF6C5CE7),
                              onTap: () {
                                Navigator.of(context).push<void>(
                                  MaterialPageRoute<void>(
                                    builder: (_) => OwnerPaidBillsPage(bills: bills),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        '13 tables — tap a table to view orders',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.95,
                        ),
                        itemCount: OrdersController.tableCount,
                        itemBuilder: (context, index) {
                          final tableNumber = index + 1;
                          final pending = orders.pendingForTable(tableNumber);
                          final hasOrders = orders.tableHasOrders(tableNumber);

                          return _TableCard(
                            tableNumber: tableNumber,
                            pendingCount: pending,
                            hasOrders: hasOrders,
                            onTap: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => OwnerTableOrdersPage(
                                    tableNumber: tableNumber,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class OwnerTableOrdersPage extends StatefulWidget {
  const OwnerTableOrdersPage({super.key, required this.tableNumber});

  final int tableNumber;

  @override
  State<OwnerTableOrdersPage> createState() => _OwnerTableOrdersPageState();
}

class _OwnerTableOrdersPageState extends State<OwnerTableOrdersPage> {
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

  @override
  Widget build(BuildContext context) {
    final orders = OrdersScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Table ${widget.tableNumber}',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListenableBuilder(
        listenable: orders,
        builder: (context, _) {
          if (orders.isLoading) {
            return const AppAsyncBody(
              loading: true,
              message: 'Loading orders…',
              child: SizedBox.shrink(),
            );
          }
          final tableOrders = orders.ordersForTable(widget.tableNumber);

          if (tableOrders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 56,
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No orders yet',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Orders from this table will appear here',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: tableOrders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              return _OrderCard(
                order: tableOrders[index],
                onServedChanged: (served) {
                  orders.setServed(tableOrders[index].id, served);
                },
                onPrepTimeSet: (minutes) {
                  orders.setPrepTime(tableOrders[index].id, minutes);
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: 0.35),
              size: 20,
            ),
        ],
      ),
    );

    if (onTap == null) return chip;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: chip,
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  const _TableCard({
    required this.tableNumber,
    required this.pendingCount,
    required this.hasOrders,
    required this.onTap,
  });

  final int tableNumber;
  final int pendingCount;
  final bool hasOrders;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = pendingCount > 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isActive
                  ? AppColors.brandOrange.withValues(alpha: 0.45)
                  : Colors.white.withValues(alpha: 0.08),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isActive
                  ? [
                      AppColors.brandOrange.withValues(alpha: 0.18),
                      const Color(0xFF15141A),
                    ]
                  : const [
                      Color(0xFF1E1C24),
                      Color(0xFF15141A),
                    ],
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.table_bar_rounded,
                      color: isActive
                          ? AppColors.brandOrange
                          : Colors.white.withValues(alpha: 0.35),
                      size: 26,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Table $tableNumber',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasOrders
                          ? (pendingCount > 0 ? '$pendingCount pending' : 'All served')
                          : 'Empty',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
              if (pendingCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accentRed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$pendingCount',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onServedChanged,
    required this.onPrepTimeSet,
  });

  final TableOrder order;
  final ValueChanged<bool> onServedChanged;
  final ValueChanged<int> onPrepTimeSet;

  static const _prepOptions = [10, 15, 20, 25, 30];

  String _formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatRemaining(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final remaining = order.remaining;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: order.isServed
              ? const Color(0xFF2ECC71).withValues(alpha: 0.35)
              : AppColors.brandOrange.withValues(alpha: 0.35),
        ),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E1C24),
            Color(0xFF15141A),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.orderNumber}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatTime(order.placedAt)} · ${order.itemCount} items · ₹${order.total}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: order.isServed
                        ? const Color(0xFF2ECC71).withValues(alpha: 0.15)
                        : order.isWaitingForChef
                            ? const Color(0xFF6C5CE7).withValues(alpha: 0.15)
                            : AppColors.brandOrange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: order.isServed
                          ? const Color(0xFF2ECC71).withValues(alpha: 0.4)
                          : order.isWaitingForChef
                              ? const Color(0xFF6C5CE7).withValues(alpha: 0.4)
                              : AppColors.brandOrange.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    order.isServed
                        ? 'Served'
                        : order.isWaitingForChef
                            ? 'Awaiting chef'
                            : 'Preparing',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: order.isServed
                          ? const Color(0xFF2ECC71)
                          : order.isWaitingForChef
                              ? const Color(0xFF6C5CE7)
                              : AppColors.brandOrange,
                    ),
                  ),
                ),
              ],
            ),
            if (!order.isServed) ...[
              const SizedBox(height: 14),
              Text(
                'Set time to serve (minutes)',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.45),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _prepOptions.map((mins) {
                  final selected = order.prepMinutes == mins && order.isPreparing;
                  return FilterChip(
                    label: Text(
                      '$mins min',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                    selected: selected,
                    onSelected: (_) => onPrepTimeSet(mins),
                    selectedColor: AppColors.brandOrange.withValues(alpha: 0.35),
                    backgroundColor: const Color(0xFF121018),
                    checkmarkColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? AppColors.brandOrange.withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  );
                }).toList(),
              ),
              if (order.isPreparing && remaining != null) ...[
                const SizedBox(height: 10),
                Text(
                  remaining == Duration.zero
                      ? 'Timer finished — mark as served when ready'
                      : 'Time left: ${_formatRemaining(remaining)}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandOrange,
                  ),
                ),
              ],
            ],
            const SizedBox(height: 14),
            ...order.lines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${line.qty}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        line.name,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                    Text(
                      '₹${line.subTotal}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatusButton(
                    label: 'Yet to serve',
                    selected: !order.isServed,
                    color: AppColors.brandOrange,
                    onTap: () => onServedChanged(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatusButton(
                    label: 'Served',
                    selected: order.isServed,
                    color: const Color(0xFF2ECC71),
                    onTap: () => onServedChanged(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: selected ? color.withValues(alpha: 0.2) : const Color(0xFF121018),
            border: Border.all(
              color: selected ? color.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? color : Colors.white.withValues(alpha: 0.45),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
