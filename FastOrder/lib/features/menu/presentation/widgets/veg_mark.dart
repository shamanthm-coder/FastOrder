import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/food_category.dart';

extension FoodCategoryDiet on FoodCategory {
  /// Green for veg, red for non-veg, null for everything else (beverages…).
  Color? get dietColor => switch (this) {
        FoodCategory.veg => AppColors.vegGreen,
        FoodCategory.nonVeg => AppColors.nonVegRed,
        _ => null,
      };
}

/// Indian-menu veg / non-veg mark: a coloured square with a dot (veg) or a
/// triangle (non-veg). Shape differs too, so it still reads without colour.
/// Renders nothing for categories that are neither.
class VegMark extends StatelessWidget {
  const VegMark({super.key, required this.category, this.size = 14});

  final FoodCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = category.dietColor;
    if (color == null) return const SizedBox.shrink();
    final isVeg = category == FoodCategory.veg;
    return Semantics(
      label: isVeg ? 'Veg' : 'Non-veg',
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.18),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: color, width: size * 0.1),
          borderRadius: BorderRadius.circular(size * 0.15),
        ),
        child: CustomPaint(painter: _MarkPainter(color: color, isVeg: isVeg)),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.color, required this.isVeg});

  final Color color;
  final bool isVeg;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (isVeg) {
      canvas.drawCircle(size.center(Offset.zero), size.shortestSide / 2, paint);
    } else {
      final path = Path()
        ..moveTo(size.width / 2, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.color != color || old.isVeg != isVeg;
}
