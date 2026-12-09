import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/food_category.dart';
import '../../domain/entities/menu_section.dart';
import '../../../../core/theme/app_colors.dart';
import 'kannada_text.dart';

class CategoryChips extends StatelessWidget {
  static const labels = <FoodCategory, String>{
    FoodCategory.all: 'All',
    FoodCategory.veg: 'Veg',
    FoodCategory.nonVeg: 'Non-Veg',
    FoodCategory.beverages: 'Beverages',
    FoodCategory.chats: 'Chats',
    FoodCategory.desserts: 'Desserts',
  };

  const CategoryChips({super.key, required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: MenuSection.ordered.length,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final section = MenuSection.ordered[index];
          final on = section == selected;
          final kannada = MenuSection.kannadaFor(section);
          return GestureDetector(
            onTap: () => onChanged(section),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: on
                      ? AppColors.brandOrange.withValues(alpha: 0.55)
                      : Colors.white.withValues(alpha: 0.08),
                ),
                gradient: on
                    ? LinearGradient(
                        colors: [
                          AppColors.brandOrange.withValues(alpha: 0.35),
                          AppColors.brandOrange.withValues(alpha: 0.12),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: on ? null : const Color(0xFF1A1822),
                boxShadow: on
                    ? [
                        BoxShadow(
                          color: AppColors.brandOrange.withValues(alpha: 0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    section,
                    style: GoogleFonts.poppins(
                      color: on ? Colors.white : Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  KannadaText(
                    kannada,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: on
                          ? Colors.white.withValues(alpha: 0.9)
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
