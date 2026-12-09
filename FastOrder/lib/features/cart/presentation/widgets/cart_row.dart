import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../menu/domain/entities/food_item.dart';
import '../../../menu/presentation/widgets/kannada_text.dart';
import '../../../menu/presentation/widgets/veg_mark.dart';
import '../../../../core/theme/customer_theme.dart';
import 'qty_button.dart';

class CartRow extends StatelessWidget {
  const CartRow({
    super.key,
    required this.item,
    required this.cartKey,
    required this.displayName,
    this.customization,
    required this.unitPrice,
    required this.qty,
    required this.onMinus,
    required this.onPlus,
    required this.onRemove,
  });
  final FoodItem item;
  final String cartKey;
  final String displayName;
  final String? customization;
  final int unitPrice;
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CustomerTheme.border),
        color: CustomerTheme.paper,
        boxShadow: [
          BoxShadow(
            color: CustomerTheme.orange.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(19),
              ),
              child: Image.asset(
                item.assetImage,
                width: 92,
                height: 92,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.category.dietColor != null) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: VegMark(category: item.category, size: 13),
                          ),
                          const SizedBox(width: 7),
                        ],
                        Expanded(
                          child: Text(
                            displayName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: CustomerTheme.ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (item.kannadaName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      KannadaText(
                        item.kannadaName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: CustomerTheme.muted,
                        ),
                      ),
                    ],
                    if (customization != null && customization!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Note: $customization',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: CustomerTheme.orange.withValues(alpha: 0.85),
                          height: 1.2,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '₹$unitPrice each',
                      style: GoogleFonts.poppins(
                        color: CustomerTheme.orange,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                QtyButton(
                  icon: Icons.remove_rounded,
                  onTap: onMinus,
                  bg: CustomerTheme.sand,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '$qty',
                    style: GoogleFonts.poppins(
                      color: CustomerTheme.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                QtyButton(
                  icon: Icons.add_rounded,
                  onTap: onPlus,
                  bg: CustomerTheme.sand,
                ),
              ],
            ),
            IconButton(
              onPressed: onRemove,
              icon: Icon(Icons.close_rounded, color: CustomerTheme.muted),
            ),
          ],
        ),
      ),
    );
  }
}
