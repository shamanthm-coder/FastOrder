import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../../../core/widgets/scrollable_list_hint.dart';
import '../../../menu/domain/entities/food_item.dart';
import '../state/cart_controller.dart';
import '../widgets/cart_row.dart';

class CartPage extends StatelessWidget {
  const CartPage({
    super.key,
    required this.items,
    required this.cart,
    required this.onOrderNow,
    this.tableNumber,
  });
  final List<FoodItem> items;
  final CartController cart;
  final VoidCallback onOrderNow;
  final int? tableNumber;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final it in items) it.id: it};
    final entries =
        cart.quantities.entries
            .where(
              (entry) =>
                  byId.containsKey(FoodItem.foodIdFromCartKey(entry.key)),
            )
            .toList()
          ..sort((a, b) => a.key.compareTo(b.key));

    int lineTotal(String cartKey, int qty) {
      final item = byId[FoodItem.foodIdFromCartKey(cartKey)];
      if (item == null) return 0;
      final variant = FoodItem.variantFromCartKey(cartKey);
      final option = item.optionForVariant(variant);
      return (option?.amount ?? 0) * qty;
    }

    final total = entries.fold<int>(
      0,
      (sum, e) => sum + lineTotal(e.key, e.value),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your cart',
            style: GoogleFonts.poppins(
              color: CustomerTheme.ink,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tableNumber != null
                ? 'Ordering for Table $tableNumber'
                : (entries.isEmpty
                      ? 'Add items from the menu'
                      : '${entries.length} line${entries.length == 1 ? '' : 's'}'),
            style: GoogleFonts.poppins(
              color: tableNumber != null
                  ? CustomerTheme.orange.withValues(alpha: 0.9)
                  : CustomerTheme.muted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: CustomerTheme.sand,
                            border: Border.all(color: CustomerTheme.border),
                          ),
                          child: Icon(
                            Icons.shopping_bag_outlined,
                            size: 56,
                            color: CustomerTheme.muted,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Your cart is empty',
                          style: GoogleFonts.poppins(
                            color: CustomerTheme.ink,
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Browse the menu to add dishes',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: CustomerTheme.muted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ScrollableListHint(
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final e = entries[index];
                      final item = byId[FoodItem.foodIdFromCartKey(e.key)]!;
                      final variant = FoodItem.variantFromCartKey(e.key);
                      return CartRow(
                        item: item,
                        cartKey: e.key,
                        displayName: item.lineNameFor(variant),
                        customization: cart.customizationFor(e.key),
                        unitPrice: lineTotal(e.key, 1),
                        qty: e.value,
                        onMinus: () => cart.add(e.key, amount: -1),
                        onPlus: () => cart.add(e.key, amount: 1),
                        onRemove: () => cart.remove(e.key),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CustomerTheme.border),
              color: CustomerTheme.paper,
            ),
            child: Row(
              children: [
                Text(
                  'Subtotal',
                  style: GoogleFonts.poppins(
                    color: CustomerTheme.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const Spacer(),
                Text(
                  '₹$total',
                  style: GoogleFonts.poppins(
                    color: CustomerTheme.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: entries.isEmpty ? null : onOrderNow,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Place order',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
