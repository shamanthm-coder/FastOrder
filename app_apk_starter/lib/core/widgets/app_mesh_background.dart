import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Shared gradient + soft orbs (matches welcome / owner aesthetic).
class AppMeshBackground extends StatelessWidget {
  const AppMeshBackground({super.key, this.showOrbs = true});

  final bool showOrbs;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.brandBlack,
                Color(0xFF1A1528),
                AppColors.brandBlack,
              ],
            ),
          ),
        ),
        if (showOrbs) ...[
          Positioned(
            top: -100,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandOrange.withValues(alpha: 0.07),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -50,
            child: IgnorePointer(
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.05),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
