import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../../bill/domain/entities/bill_line.dart';
import '../../../bill/domain/entities/table_bill_record.dart';
import '../../../bill/presentation/state/bills_scope.dart';
import '../../../cart/presentation/widgets/qty_button.dart';

class OwnerPendingBillEditPage extends StatefulWidget {
  const OwnerPendingBillEditPage({super.key, required this.record});

  final TableBillRecord record;

  @override
  State<OwnerPendingBillEditPage> createState() =>
      _OwnerPendingBillEditPageState();
}

class _OwnerPendingBillEditPageState extends State<OwnerPendingBillEditPage> {
  late List<_EditableLine> _lines;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _lines = [
      for (final line in widget.record.lines)
        _EditableLine(
          id: line.id,
          name: line.name,
          qty: line.qty,
          unitPrice: line.unitPrice,
          customization: line.customization ?? '',
        ),
    ];
  }

  int get _total => _lines.fold<int>(0, (sum, line) => sum + line.subTotal);

  Future<void> _save() async {
    if (_lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Add at least one item', style: GoogleFonts.poppins()),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final bills = BillsScope.of(context);
    final updated = [
      for (final line in _lines)
        BillLine(
          id: line.id,
          name: line.name.trim().isEmpty ? 'Item' : line.name.trim(),
          qty: line.qty.clamp(1, 99),
          unitPrice: line.unitPrice.clamp(0, 999999),
          customization: line.customization.trim().isEmpty
              ? null
              : line.customization.trim(),
        ),
    ];
    await bills.updateUnpaidBill(widget.record.id, updated);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  void _removeLine(int index) {
    setState(() => _lines.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'Edit bill · Table ${widget.record.tableNumber}',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    'Save',
                    style: GoogleFonts.poppins(
                      color: CustomerTheme.orange,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text(
                'Adjust quantities and prices. Changes sync to the customer bill.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: CustomerTheme.muted,
                  height: 1.4,
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                itemCount: _lines.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _EditLineCard(
                    line: _lines[index],
                    onChanged: () => setState(() {}),
                    onRemove: () => _removeLine(index),
                  );
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: CustomerTheme.paper,
                border: Border.all(color: CustomerTheme.border),
              ),
              child: Row(
                children: [
                  Text(
                    'New total',
                    style: GoogleFonts.poppins(
                      color: CustomerTheme.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '₹$_total',
                    style: GoogleFonts.poppins(
                      color: CustomerTheme.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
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

class _EditableLine {
  _EditableLine({
    required this.id,
    required this.name,
    required this.qty,
    required this.unitPrice,
    required this.customization,
  });

  final String id;
  final String name;
  int qty;
  int unitPrice;
  final String customization;

  int get subTotal => qty * unitPrice;
}

class _EditLineCard extends StatefulWidget {
  const _EditLineCard({
    required this.line,
    required this.onChanged,
    required this.onRemove,
  });

  final _EditableLine line;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  State<_EditLineCard> createState() => _EditLineCardState();
}

class _EditLineCardState extends State<_EditLineCard> {
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(text: '${widget.line.unitPrice}');
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.line;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: CustomerTheme.paper,
        border: Border.all(color: CustomerTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  line.name,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: CustomerTheme.ink,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                onPressed: widget.onRemove,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: CustomerTheme.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              QtyButton(
                icon: Icons.remove_rounded,
                onTap: () {
                  if (line.qty > 1) {
                    line.qty--;
                    widget.onChanged();
                  }
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '${line.qty}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: CustomerTheme.ink,
                    fontSize: 16,
                  ),
                ),
              ),
              QtyButton(
                icon: Icons.add_rounded,
                onTap: () {
                  line.qty++;
                  widget.onChanged();
                },
              ),
              const Spacer(),
              SizedBox(
                width: 88,
                child: TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: GoogleFonts.poppins(color: CustomerTheme.ink),
                  decoration: InputDecoration(
                    labelText: 'Price',
                    labelStyle: GoogleFonts.poppins(fontSize: 12),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (v) {
                    line.unitPrice = int.tryParse(v) ?? line.unitPrice;
                    widget.onChanged();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Line total · ₹${line.subTotal}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: CustomerTheme.orange,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
