import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../cart/presentation/state/cart_scope.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/menu_curations.dart';
import '../../../../core/theme/app_colors.dart';
import 'add_to_cart_sheet.dart';
import 'food_availability_overlay.dart';
import 'kannada_text.dart';
import 'veg_mark.dart';

/// Compact card for horizontal menu carousels.
class FoodCardHorizontal extends StatelessWidget {
  const FoodCardHorizontal({
    super.key,
    required this.item,
    required this.onOpen,
    this.width = 168,
  });

  final FoodItem item;
  final VoidCallback onOpen;
  final double width;

  static const imageHeight = 118.0;
  static const cardHeight = 210.0;

  void _onAddTap(BuildContext context) {
    if (!item.isOrderableNow) {
      onOpen();
      return;
    }
    if (!item.canOrder) {
      onOpen();
      return;
    }
    showAddToCartSheet(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final inCart = item.qtyInCart(cart.quantities);
    final rating = MenuCurations.rating(item);
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final cacheW = (width * dpr).round();
    final cacheH = (imageHeight * dpr).round();
    final dietColor = item.category.dietColor;

    return SizedBox(
      width: width,
      height: cardHeight,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: dietColor?.withValues(alpha: 0.55) ??
                    Colors.white.withValues(alpha: 0.08),
                width: dietColor != null ? 1.4 : 1,
              ),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E1C24), Color(0xFF15141A)],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: imageHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'food_${item.id}',
                          child: Image.asset(
                            item.assetImage,
                            fit: BoxFit.cover,
                            cacheWidth: cacheW,
                            cacheHeight: cacheH,
                            filterQuality: FilterQuality.low,
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.05),
                                Colors.black.withValues(alpha: 0.5),
                              ],
                            ),
                          ),
                        ),
                        FoodAvailabilityOverlay(item: item, compact: true),
                        if (item.isOrderableNow) ...[
                        Positioned(
                          left: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star_rounded, size: 14, color: Colors.amber.shade400),
                                const SizedBox(width: 3),
                                Text(
                                  rating.toStringAsFixed(1),
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          right: 6,
                          bottom: 6,
                          child: inCart > 0
                              ? Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentRed,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '$inCart in cart',
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10,
                                    ),
                                  ),
                                )
                              : _AddChip(
                                  onTap: () => _onAddTap(context),
                                ),
                        ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            if (dietColor != null) ...[
                              VegMark(category: item.category, size: 12),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  height: 1.2,
                                  color: Colors.white,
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
                              fontSize: 10,
                              height: 1.15,
                              color: Colors.white.withValues(alpha: 0.58),
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          item.priceLabel,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandOrange,
                            fontSize: 13,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.accentRed,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Add',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.add_rounded, color: Colors.white, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
