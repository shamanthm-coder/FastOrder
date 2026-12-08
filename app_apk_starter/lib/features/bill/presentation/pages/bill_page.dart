import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/bill.dart';
import '../../domain/entities/bill_line.dart';
import '../../domain/entities/table_bill_record.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/scrollable_list_hint.dart';
import 'paid_bill_detail_page.dart';

class BillPage extends StatelessWidget {
  const BillPage({
    super.key,
    required this.bill,
    required this.paidBills,
    required this.tableNumber,
    required this.onPayBill,
  });

  final Bill? bill;
  final List<TableBillRecord> paidBills;
  final int? tableNumber;
  final VoidCallback? onPayBill;

  @override
  Widget build(BuildContext context) {
    final hasCurrent = bill != null && bill!.lines.isNotEmpty;
    final hasPaid = paidBills.isNotEmpty;

    if (!hasCurrent && !hasPaid) {
      return _EmptyBillState(tableNumber: tableNumber);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bill',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tableNumber != null
                ? 'Table $tableNumber · ${hasCurrent ? 'Unpaid bill open' : 'Payment history'}'
                : 'Your bills and receipts',
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.52),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ScrollableListHint(
              itemCount: _billItemCount(hasCurrent: hasCurrent, hasPaid: hasPaid, paidCount: paidBills.length),
              itemBuilder: (context, index) {
                return _billListChild(
                  index: index,
                  hasCurrent: hasCurrent,
                  hasPaid: hasPaid,
                  bill: bill,
                  paidBills: paidBills,
                  tableNumber: tableNumber,
                  onPayBill: onPayBill,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBillState extends StatelessWidget {
  const _EmptyBillState({this.tableNumber});

  final int? tableNumber;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bill',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tableNumber != null
                ? 'Table $tableNumber · No bills yet'
                : 'Complete an order to see your receipt',
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.52),
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF1A1822),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      size: 56,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'No bill yet',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Order from the menu to build your bill',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 14,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.white.withValues(alpha: 0.5),
        letterSpacing: 0.3,
      ),
    );
  }
}

class _CurrentBillCard extends StatelessWidget {
  const _CurrentBillCard({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.brandOrange.withValues(alpha: 0.35)),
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
                Text(
                  'Order #${bill.orderNumber}',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.brandOrange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Unpaid',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandOrange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...bill.lines.map((line) => _BillLineRow(line: line)),
            const SizedBox(height: 12),
            Divider(color: Colors.white.withValues(alpha: 0.08)),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Total',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '₹${bill.total}',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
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

class _PaidBillTile extends StatelessWidget {
  const _PaidBillTile({
    required this.record,
    required this.tableNumber,
  });

  final TableBillRecord record;
  final int? tableNumber;

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PaidBillDetailPage(
                record: record,
                tableNumber: tableNumber,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF2ECC71).withValues(alpha: 0.3)),
            color: const Color(0xFF1A1822),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${record.orderNumber}',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Paid ${_formatTime(record.paidAt)} · ${record.itemCount} items · Tap for receipt',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '₹${record.total}',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF2ECC71),
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

int _billItemCount({
  required bool hasCurrent,
  required bool hasPaid,
  required int paidCount,
}) {
  var count = 0;
  if (hasCurrent) count += 4;
  if (hasPaid) count += 1 + paidCount;
  return count;
}

Widget _billListChild({
  required int index,
  required bool hasCurrent,
  required bool hasPaid,
  required Bill? bill,
  required List<TableBillRecord> paidBills,
  required int? tableNumber,
  required VoidCallback? onPayBill,
}) {
  var i = index;
  if (hasCurrent) {
    if (i == 0) return const _SectionTitle('Yet to pay');
    if (i == 1) return const SizedBox(height: 10);
    if (i == 2) return _CurrentBillCard(bill: bill!);
    if (i == 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onPayBill,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Pay ₹${bill!.total}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      );
    }
    i -= 4;
  }
  if (hasPaid) {
    if (i == 0) return const _SectionTitle('Paid bills');
    if (i == 1) return const SizedBox(height: 10);
    final record = paidBills[i - 2];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _PaidBillTile(
        record: record,
        tableNumber: tableNumber,
      ),
    );
  }
  return const SizedBox.shrink();
}

class _BillLineRow extends StatelessWidget {
  const _BillLineRow({required this.line});

  final BillLine line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 14,
                  ),
                ),
                if (line.customization != null && line.customization!.isNotEmpty)
                  Text(
                    'Note: ${line.customization}',
                    style: GoogleFonts.poppins(
                      color: AppColors.brandOrange.withValues(alpha: 0.8),
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '${line.qty} × ₹${line.unitPrice}',
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '₹${line.subTotal}',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
