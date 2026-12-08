import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class BottomBar extends StatelessWidget {
  const BottomBar({
    super.key,
    required this.index,
    required this.onChanged,
    this.cartItemCount = 0,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final int cartItemCount;

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      height: 72,
      notchMargin: 10,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      elevation: 0,
      color: Colors.transparent,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF121018).withValues(alpha: 0.94),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              _NavIcon(
                icon: Icons.home_rounded,
                label: 'Home',
                selected: index == 0,
                onTap: () => onChanged(0),
              ),
              _NavIcon(
                icon: Icons.shopping_bag_outlined,
                label: 'Cart',
                selected: index == 1,
                badgeCount: cartItemCount,
                onTap: () => onChanged(1),
              ),
              const Spacer(),
              _NavIcon(
                icon: Icons.receipt_long_rounded,
                label: 'Bill',
                selected: index == 2,
                onTap: () => onChanged(2),
              ),
              _NavIcon(
                icon: Icons.person_rounded,
                label: 'Profile',
                selected: index == 3,
                onTap: () => onChanged(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.brandOrange.withValues(alpha: 0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: selected
                            ? AppColors.brandOrange
                            : Colors.white.withValues(alpha: 0.45),
                        size: 24,
                      ),
                    ),
                    if (badgeCount > 0)
                      Positioned(
                        right: -2,
                        top: -4,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: AppColors.accentRed,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFF121018), width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            badgeCount > 99 ? '99+' : '$badgeCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.brandOrange
                        : Colors.white.withValues(alpha: 0.38),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
