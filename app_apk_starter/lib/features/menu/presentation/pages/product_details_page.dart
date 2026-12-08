import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_mesh_background.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/entities/price_option.dart';
import '../widgets/add_to_cart_sheet.dart';
import '../widgets/food_availability_overlay.dart';
import '../widgets/kannada_text.dart';

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key, required this.item});
  final FoodItem item;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  PriceOption? _selected;

  FoodItem get item => widget.item;

  @override
  void initState() {
    super.initState();
    _selected = item.priceOptions.firstWhere(
      (o) => o.isOrderable,
      orElse: () => item.priceOptions.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canOrder = item.isOrderableNow && (_selected?.isOrderable ?? false);

    return Scaffold(
      backgroundColor: AppColors.brandBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppMeshBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 12, 8),
                  child: Row(
                    children: [
                      Material(
                        color: const Color(0xFF1E1C24),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () => Navigator.of(context).maybePop(),
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.menuSection,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    children: [
                      Hero(
                        tag: 'food_${item.id}',
                        child: Material(
                          color: Colors.transparent,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: AspectRatio(
                              aspectRatio: 1.15,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(item.assetImage, fit: BoxFit.cover),
                                  FoodAvailabilityOverlay(item: item),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        item.name,
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      KannadaText(
                        item.kannadaName,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.72),
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (item.priceOptions.length > 1) ...[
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
                            for (final option in item.priceOptions)
                              _SizeChip(
                                option: option,
                                selected: _selected == option,
                                onTap: option.isOrderable
                                    ? () => setState(() => _selected = option)
                                    : null,
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: AppColors.brandOrange.withValues(alpha: 0.18),
                          border: Border.all(
                            color: AppColors.brandOrange.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          _selected?.display ?? item.priceLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandOrange,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: const Color(0xFF1A1822),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                        ),
                        child: Text(
                          item.description,
                          style: GoogleFonts.poppins(
                            color: Colors.white.withValues(alpha: 0.82),
                            height: 1.5,
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: !canOrder
                              ? null
                              : () => showAddToCartSheet(context, item),
                          icon: const Icon(Icons.add_shopping_cart_rounded, size: 22),
                          label: Text(
                            !item.isOrderableNow
                                ? (item.isScheduled
                                    ? (item.shouldShowAvailabilityCountdown
                                        ? 'Available soon'
                                        : 'Available at ${FoodItem.formatAvailableTime(item.availableAt!)}')
                                    : 'Not available')
                                : (canOrder ? 'Add to cart' : 'Ask staff for price'),
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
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
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.option,
    required this.selected,
    this.onTap,
  });

  final PriceOption option;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = option.label.isEmpty ? 'Regular' : option.label[0].toUpperCase() + option.label.substring(1);
    return FilterChip(
      selected: selected,
      onSelected: onTap == null ? null : (_) => onTap!(),
      label: Text('$label · ${option.display}'),
      labelStyle: GoogleFonts.poppins(
        fontWeight: FontWeight.w600,
        fontSize: 12,
        color: onTap == null
            ? Colors.white.withValues(alpha: 0.35)
            : (selected ? Colors.white : Colors.white.withValues(alpha: 0.75)),
      ),
      selectedColor: AppColors.brandOrange.withValues(alpha: 0.35),
      backgroundColor: const Color(0xFF1A1822),
      side: BorderSide(
        color: selected
            ? AppColors.brandOrange.withValues(alpha: 0.5)
            : Colors.white.withValues(alpha: 0.08),
      ),
      showCheckmark: false,
    );
  }
}
