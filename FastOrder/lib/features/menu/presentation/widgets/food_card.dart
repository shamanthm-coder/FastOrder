import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../cart/presentation/state/cart_scope.dart';
import '../../../cart/presentation/widgets/qty_button.dart';
import '../../domain/entities/food_item.dart';
import '../../../../core/theme/app_colors.dart';
import 'food_availability_overlay.dart';

class FoodCard extends StatelessWidget {
  const FoodCard({
    super.key,
    required this.item,
    required this.onOpen,
  });
  final FoodItem item;
  final VoidCallback onOpen;

  String get _defaultCartKey {
    final option = item.priceOptions.firstWhere(
      (o) => o.isOrderable,
      orElse: () => item.priceOptions.first,
    );
    final variant = option.label.isEmpty
        ? ''
        : option.label[0].toUpperCase() + option.label.substring(1);
    return item.cartKeyFor(variant);
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final multiSize = item.priceOptions.length > 1;
    final qty = multiSize ? 0 : (cart.quantities[_defaultCartKey] ?? 0);
    final canQuickAdd = item.isOrderableNow && item.canOrder && !multiSize;
    final dpr = MediaQuery.of(context).devicePixelRatio;
    // The card image is roughly square-ish, keep decode size modest to avoid jank.
    final cacheW = (320 * dpr).round();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1E1C24),
                Color(0xFF15141A),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.brandOrange.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(21),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: 1.25,
                      child: Hero(
                        tag: 'food_${item.id}',
                        child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            item.assetImage,
                            fit: BoxFit.cover,
                            cacheWidth: cacheW,
                            filterQuality: FilterQuality.low,
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.05),
                                  Colors.black.withValues(alpha: 0.45),
                                ],
                              ),
                            ),
                          ),
                          FoodAvailabilityOverlay(item: item),
                        ],
                      ),
                    ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                height: 1.15,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.menuSection,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white.withValues(alpha: 0.48),
                                fontWeight: FontWeight.w500,
                                fontSize: 11,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Text(
                                  item.priceLabel,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandOrange,
                                    fontSize: 13,
                                  ),
                                ),
                                const Spacer(),
                                Icon(Icons.star_rounded, size: 16, color: Colors.amber.shade400),
                                const SizedBox(width: 3),
                                Text(
                                  '4.${(item.id.hashCode % 6) + 2}',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.75),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: item.isOrderableNow
                      ? (qty <= 0
                      ? Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: canQuickAdd
                                ? () => cart.add(_defaultCartKey)
                                : onOpen,
                            borderRadius: BorderRadius.circular(999),
                            child: Ink(
                              decoration: BoxDecoration(
                                color: AppColors.accentRed,
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.accentRed.withValues(alpha: 0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      canQuickAdd ? 'Add' : 'Sizes',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.accentRed,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentRed.withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              QtyButton(
                                icon: Icons.remove_rounded,
                                onTap: () => cart.add(_defaultCartKey, amount: -1),
                                size: 28,
                                radius: 10,
                                bg: Colors.white.withValues(alpha: 0.22),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  '$qty',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              QtyButton(
                                icon: Icons.add_rounded,
                                onTap: canQuickAdd
                                    ? () => cart.add(_defaultCartKey, amount: 1)
                                    : onOpen,
                                size: 28,
                                radius: 10,
                                bg: Colors.white.withValues(alpha: 0.22),
                              ),
                            ],
                          ),
                        ))
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
