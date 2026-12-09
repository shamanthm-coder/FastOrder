import 'package:flutter/material.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../domain/entities/table_bill_record.dart';

class PaymentSuccessPage extends StatelessWidget {
  const PaymentSuccessPage({
    super.key,
    required this.record,
    required this.isTestPayment,
    required this.onViewReceipt,
  });

  final TableBillRecord record;
  final bool isTestPayment;
  final ValueChanged<BuildContext> onViewReceipt;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: CustomerTheme.data,
      child: Scaffold(
        appBar: AppBar(title: const CustomerWordmark()),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 104,
              color: CustomerTheme.green,
            ),
            const SizedBox(height: 24),
            Text(
              isTestPayment ? 'Test payment successful' : 'Payment successful',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '₹${record.total} paid',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, color: CustomerTheme.muted),
            ),
            const SizedBox(height: 12),
            Center(
              child: Chip(
                backgroundColor: CustomerTheme.sand,
                label: Text('Order #${record.orderNumber}'),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton(
            onPressed: () => onViewReceipt(context),
            child: const Text('View receipt'),
          ),
        ),
      ),
    );
  }
}
