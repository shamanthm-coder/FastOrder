import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/food_category.dart';
import 'filter_button.dart';
import 'search_field.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.searchQuery,
    required this.onQuery,
    required this.categoryFilter,
    required this.onCategoryFilter,
    this.onSwitchRole,
    this.tableNumber,
  });
  final String searchQuery;
  final ValueChanged<String> onQuery;
  final FoodCategory categoryFilter;
  final ValueChanged<FoodCategory> onCategoryFilter;
  final VoidCallback? onSwitchRole;
  final int? tableNumber;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandOrange.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/fast_order_logo.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    cacheWidth:
                        (40 * MediaQuery.of(context).devicePixelRatio).round(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fast Order',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      tableNumber != null ? 'Table $tableNumber' : 'Scan • Order • Enjoy',
                      style: GoogleFonts.poppins(
                        color: tableNumber != null
                            ? AppColors.brandOrange.withValues(alpha: 0.95)
                            : Colors.white.withValues(alpha: 0.55),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (onSwitchRole != null)
                Material(
                  color: const Color(0xFF1E1C24),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: onSwitchRole,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Icon(
                        Icons.swap_horiz_rounded,
                        color: AppColors.brandOrange.withValues(alpha: 0.95),
                        size: 22,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              color: const Color(0xFF14131A).withValues(alpha: 0.9),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SearchField(
                    value: searchQuery,
                    onChanged: onQuery,
                  ),
                ),
                const SizedBox(width: 8),
                FilterButton(
                  selected: categoryFilter,
                  onChanged: onCategoryFilter,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}
