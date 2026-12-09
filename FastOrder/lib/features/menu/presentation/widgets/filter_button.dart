import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../domain/entities/food_category.dart';
import 'veg_mark.dart';

class FilterButton extends StatelessWidget {
  const FilterButton({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final FoodCategory selected;
  final ValueChanged<FoodCategory> onChanged;

  static const _options = <FoodCategory>[
    FoodCategory.all,
    FoodCategory.veg,
    FoodCategory.nonVeg,
    FoodCategory.beverages,
  ];

  static const _labels = <FoodCategory, String>{
    FoodCategory.all: 'All items',
    FoodCategory.veg: 'Veg only',
    FoodCategory.nonVeg: 'Non-veg only',
    FoodCategory.beverages: 'Beverages',
  };

  @override
  Widget build(BuildContext context) {
    final active = selected != FoodCategory.all;

    return Material(
      color: active
          ? CustomerTheme.orange.withValues(alpha: 0.28)
          : CustomerTheme.orange.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(16),
      child: PopupMenuButton<FoodCategory>(
        onSelected: onChanged,
        color: CustomerTheme.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        offset: const Offset(0, 52),
        itemBuilder: (context) => [
          for (final option in _options)
            PopupMenuItem<FoodCategory>(
              value: option,
              child: Row(
                children: [
                  Icon(
                    selected == option
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    size: 20,
                    color: selected == option
                        ? CustomerTheme.orange
                        : CustomerTheme.muted,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _labels[option]!,
                    style: GoogleFonts.poppins(
                      color: CustomerTheme.ink,
                      fontWeight: selected == option
                          ? FontWeight.w700
                          : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  if (option.dietColor != null) ...[
                    const SizedBox(width: 8),
                    VegMark(category: option, size: 14),
                  ],
                ],
              ),
            ),
        ],
        child: SizedBox(
          width: 50,
          height: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.tune_rounded,
                color: active ? CustomerTheme.ink : CustomerTheme.orange,
                size: 24,
              ),
              if (active)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: CustomerTheme.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
