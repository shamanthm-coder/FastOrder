import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../cart/presentation/state/cart_scope.dart';
import '../../../cart/presentation/widgets/qty_button.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/entities/price_option.dart';
import 'kannada_text.dart';

/// Shows size (plate / half / full), quantity, customization, then adds to cart.
Future<void> showAddToCartSheet(BuildContext context, FoodItem item) {
  if (!item.isOrderableNow) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1A1822),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: _AddToCartSheet(item: item),
    ),
  );
}

class _AddToCartSheet extends StatefulWidget {
  const _AddToCartSheet({required this.item});

  final FoodItem item;

  @override
  State<_AddToCartSheet> createState() => _AddToCartSheetState();
}

class _AddToCartSheetState extends State<_AddToCartSheet> {
  late PriceOption _selected;
  int _qty = 1;
  final _customizationController = TextEditingController();

  FoodItem get item => widget.item;

  List<PriceOption> get _orderableOptions =>
      item.priceOptions.where((o) => o.isOrderable).toList();

  @override
  void initState() {
    super.initState();
    final options = _orderableOptions;
    _selected = options.isNotEmpty ? options.first : item.priceOptions.first;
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
        backgroundColor: const Color(0xFF2A2835),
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
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            item.name,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (item.kannadaName.isNotEmpty) ...[
            const SizedBox(height: 4),
            KannadaText(
              item.kannadaName,
              style: TextStyle(
                fontSize: 15,
                color: Colors.white.withValues(alpha: 0.65),
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (!item.canOrder)
            Text(
              'Price on request — ask staff to add this item.',
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            )
          else ...[
            if (options.length > 1) ...[
              Text(
                'Select size',
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.55),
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
                      selectedColor: AppColors.brandOrange.withValues(alpha: 0.35),
                      backgroundColor: const Color(0xFF252330),
                      labelStyle: TextStyle(
                        color: _selected == option
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.75),
                      ),
                      side: BorderSide(
                        color: _selected == option
                            ? AppColors.brandOrange.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.08),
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
                color: Colors.white.withValues(alpha: 0.55),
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
                  bg: const Color(0xFF2A2835),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    '$_qty',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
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
                  bg: const Color(0xFF2A2835),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Customisation',
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.55),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _customizationController,
              maxLines: 3,
              minLines: 2,
              cursorColor: AppColors.brandOrange,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'e.g. less spicy, no onion, extra gravy…',
                hintStyle: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 13,
                ),
                filled: true,
                fillColor: const Color(0xFF252330),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: AppColors.brandOrange.withValues(alpha: 0.55),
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
                  color: AppColors.brandOrange,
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              canAdd ? 'Add to cart' : 'Unavailable',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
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
