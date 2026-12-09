import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../bill/domain/entities/table_bill_record.dart';
import '../../../bill/presentation/pages/paid_bill_detail_page.dart';
import '../../../bill/presentation/state/bills_controller.dart';

class OwnerPaidBillsPage extends StatefulWidget {
  const OwnerPaidBillsPage({super.key, required this.bills});

  final BillsController bills;

  @override
  State<OwnerPaidBillsPage> createState() => _OwnerPaidBillsPageState();
}

class _OwnerPaidBillsPageState extends State<OwnerPaidBillsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.bills.markPaidBillsAsViewed();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bills = widget.bills;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'Paid today',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: bills,
          builder: (context, _) {
            if (bills.isLoading) {
              return const AppAsyncBody(
                loading: true,
                message: 'Loading bills…',
                child: SizedBox.shrink(),
              );
            }
            final paid = bills.paidBills;

            if (paid.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 56,
                        color: CustomerTheme.muted,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No paid bills yet',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: CustomerTheme.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Paid customer bills will appear here',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: CustomerTheme.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final totalRevenue = paid.fold<int>(
              0,
              (sum, record) => sum + record.total,
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: CustomerTheme.green.withValues(alpha: 0.1),
                      border: Border.all(
                        color: CustomerTheme.green.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${paid.length} bills paid',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  color: CustomerTheme.ink,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'Tap a bill to view full receipt',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: CustomerTheme.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹$totalRevenue',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            color: CustomerTheme.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: paid.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _PaidBillCard(record: paid[index]);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PaidBillCard extends StatelessWidget {
  const _PaidBillCard({required this.record});

  final TableBillRecord record;

  String _formatTime(DateTime? time) {
    if (time == null) return '—';
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _openDetail(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            PaidBillDetailPage(record: record, tableNumber: record.tableNumber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openDetail(context),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: CustomerTheme.paper,
          border: Border.all(color: CustomerTheme.green.withValues(alpha: 0.3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: CustomerTheme.orange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Table ${record.tableNumber}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: CustomerTheme.orange,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${record.orderNumber}',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        color: CustomerTheme.ink,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Paid ${_formatTime(record.paidAt)} · ${record.itemCount} items',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: CustomerTheme.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${record.total}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: CustomerTheme.green,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, color: CustomerTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}
