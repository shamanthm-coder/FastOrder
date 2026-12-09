import 'package:flutter/material.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../domain/entities/table_bill_record.dart';

class PaidBillDetailPage extends StatelessWidget {
  const PaidBillDetailPage({super.key, required this.record, this.tableNumber});

  final TableBillRecord record;
  final int? tableNumber;

  String _formatDateTime(DateTime? time) {
    if (time == null) return '—';
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    final day = time.day.toString().padLeft(2, '0');
    final month = time.month.toString().padLeft(2, '0');
    return '$day/$month · $h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final tableLabel = tableNumber ?? record.tableNumber;

    return Theme(
      data: CustomerTheme.data,
      child: Scaffold(
        appBar: AppBar(title: const CustomerWordmark()),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Text(
              'Receipt',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: CustomerTheme.paper,
                border: Border.all(color: CustomerTheme.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Order #${record.orderNumber}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Chip(
                        avatar: Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: CustomerTheme.green,
                        ),
                        label: Text(
                          'Paid',
                          style: TextStyle(
                            color: CustomerTheme.green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Table $tableLabel',
                    style: const TextStyle(color: CustomerTheme.muted),
                  ),
                  Text(
                    _formatDateTime(record.paidAt),
                    style: const TextStyle(color: CustomerTheme.muted),
                  ),
                  const Divider(height: 28),
                  for (final line in record.lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Qty ${line.qty}',
                                  style: const TextStyle(
                                    color: CustomerTheme.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${line.subTotal}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: CustomerTheme.sand,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Total paid',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          '₹${record.total}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
