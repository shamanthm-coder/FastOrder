import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/food_item.dart';
import 'food_card_horizontal.dart';
import 'kannada_text.dart';

class MenuHorizontalSection extends StatelessWidget {
  const MenuHorizontalSection({
    super.key,
    required this.title,
    required this.items,
    required this.onOpen,
    this.subtitle,
    this.titleKannada,
    this.icon,
    this.onSeeAll,
  });

  final String title;
  final String? titleKannada;
  final String? subtitle;
  final IconData? icon;
  final List<FoodItem> items;
  final ValueChanged<FoodItem> onOpen;
  final VoidCallback? onSeeAll;

  static const _cardWidth = 168.0;
  static const _rowHeight = FoodCardHorizontal.cardHeight;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.brandOrange.withValues(alpha: 0.15),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.brandOrange),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (titleKannada != null && titleKannada!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      KannadaText(
                        titleKannada!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onSeeAll != null)
                TextButton(
                  onPressed: onSeeAll,
                  child: Text(
                    'See all',
                    style: GoogleFonts.poppins(
                      color: AppColors.brandOrange,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: _rowHeight,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return FoodCardHorizontal(
                item: item,
                width: _cardWidth,
                onOpen: () => onOpen(item),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
