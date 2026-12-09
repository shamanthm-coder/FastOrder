import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../../cart/presentation/state/cart_scope.dart';
import '../../../cart/presentation/widgets/qty_button.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/entities/price_option.dart';
import 'kannada_text.dart';
import 'veg_mark.dart';

/// Shows size (plate / half / full), quantity, customization, then adds to cart.
Future<void> showAddToCartSheet(
  BuildContext context,
  FoodItem item, {
  PriceOption? initialOption,
  int initialQuantity = 1,
}) {
  if (!item.isOrderableNow) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: CustomerTheme.sand,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: _AddToCartSheet(
        item: item,
        initialOption: initialOption,
        initialQuantity: initialQuantity,
      ),
    ),
  );
}

class _AddToCartSheet extends StatefulWidget {
  const _AddToCartSheet({
    required this.item,
    this.initialOption,
    required this.initialQuantity,
  });

  final FoodItem item;
  final PriceOption? initialOption;
  final int initialQuantity;

  @override
  State<_AddToCartSheet> createState() => _AddToCartSheetState();
}

class _AddToCartSheetState extends State<_AddToCartSheet> {
  late PriceOption _selected;
  late int _qty;
  final _customizationController = TextEditingController();

  FoodItem get item => widget.item;

  List<PriceOption> get _orderableOptions =>
      item.priceOptions.where((o) => o.isOrderable).toList();

  @override
  void initState() {
    super.initState();
    _qty = widget.initialQuantity;
    final options = _orderableOptions;
    _selected =
        widget.initialOption ??
        (options.isNotEmpty ? options.first : item.priceOptions.first);
  }

  @override
  void dispose() {
    _customizationController.dispose();
    super.dispose();
  }

  String _variantLabel(PriceOption option) {
    if (option.label.isEmpty) return '';
    return option.label[0].toUpperCase() + option.label.substring(1);
  }

  void _addToCart() {
    if (!item.isOrderableNow || !_selected.isOrderable) return;
    final cart = CartScope.of(context);
    final baseKey = item.cartKeyFor(_variantLabel(_selected));
    final note = _customizationController.text.trim();
    cart.add(baseKey, amount: _qty, customization: note.isEmpty ? null : note);
    Navigator.of(context).pop();
    final label = item.lineNameFor(
      _variantLabel(_selected).isEmpty ? null : _variantLabel(_selected),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$label × $_qty added${note.isNotEmpty ? ' · $note' : ''}',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        backgroundColor: CustomerTheme.ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = _orderableOptions;
    final canAdd = item.isOrderableNow && _selected.isOrderable;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        20 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: CustomerTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.category.dietColor != null) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: VegMark(category: item.category, size: 16),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  item.name,
                  style: GoogleFonts.poppins(
                    color: CustomerTheme.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (item.kannadaName.isNotEmpty) ...[
            const SizedBox(height: 4),
            KannadaText(
              item.kannadaName,
              style: TextStyle(fontSize: 15, color: CustomerTheme.muted),
            ),
          ],
          const SizedBox(height: 20),
          if (!item.canOrder)
            Text(
              'Price on request — ask staff to add this item.',
              style: GoogleFonts.poppins(
                color: CustomerTheme.muted,
                fontSize: 14,
              ),
            )
          else ...[
            if (options.length > 1) ...[
              Text(
                'Select size',
                style: GoogleFonts.poppins(
                  color: CustomerTheme.muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in options)
                    ChoiceChip(
                      label: Text(
                        '${_sizeLabel(option)} · ${option.display}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      selected: _selected == option,
                      onSelected: (_) => setState(() => _selected = option),
                      selectedColor: CustomerTheme.orange.withValues(
                        alpha: 0.35,
                      ),
                      backgroundColor: CustomerTheme.paper,
                      labelStyle: TextStyle(
                        color: _selected == option
                            ? CustomerTheme.ink
                            : CustomerTheme.muted,
                      ),
                      side: BorderSide(
                        color: _selected == option
                            ? CustomerTheme.orange.withValues(alpha: 0.5)
                            : CustomerTheme.border,
                      ),
                      showCheckmark: false,
                    ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            Text(
              'Quantity',
              style: GoogleFonts.poppins(
                color: CustomerTheme.muted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                QtyButton(
                  icon: Icons.remove_rounded,
                  onTap: _qty > 1 ? () => setState(() => _qty--) : () {},
                  size: 44,
                  radius: 14,
                  bg: CustomerTheme.sand,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    '$_qty',
                    style: GoogleFonts.poppins(
                      color: CustomerTheme.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                    ),
                  ),
                ),
                QtyButton(
                  icon: Icons.add_rounded,
                  onTap: () => setState(() => _qty++),
                  size: 44,
                  radius: 14,
                  bg: CustomerTheme.sand,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Customisation',
              style: GoogleFonts.poppins(
                color: CustomerTheme.muted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _customizationController,
              maxLines: 3,
              minLines: 2,
              cursorColor: CustomerTheme.orange,
              style: GoogleFonts.poppins(
                color: CustomerTheme.ink,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. less spicy, no onion, extra gravy…',
                hintStyle: GoogleFonts.poppins(
                  color: CustomerTheme.muted,
                  fontSize: 13,
                ),
                filled: true,
                fillColor: CustomerTheme.paper,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: CustomerTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: CustomerTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: CustomerTheme.orange.withValues(alpha: 0.55),
                  ),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Total · ${_selected.display} × $_qty = ₹${(_selected.amount ?? 0) * _qty}',
                style: GoogleFonts.poppins(
                  color: CustomerTheme.orange,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: canAdd ? _addToCart : null,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              canAdd ? 'Add to cart' : 'Unavailable',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _sizeLabel(PriceOption option) {
    if (option.label.isEmpty) return 'Regular';
    return option.label[0].toUpperCase() + option.label.substring(1);
  }
}
