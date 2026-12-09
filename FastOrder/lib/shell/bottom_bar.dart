import 'package:flutter/material.dart';

import '../core/theme/customer_theme.dart';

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
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: CustomerTheme.border)),
      ),
      child: NavigationBar(
        backgroundColor: CustomerTheme.ivory,
        surfaceTintColor: Colors.transparent,
        indicatorColor: CustomerTheme.sand,
        height: 66,
        selectedIndex: switch (index) {
          1 => 1,
          2 || 3 || 4 => 2,
          _ => 0,
        },
        onDestinationSelected: (tab) => onChanged(tab == 2 ? 3 : tab),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.restaurant_menu_rounded),
            selectedIcon: Icon(
              Icons.restaurant_menu_rounded,
              color: CustomerTheme.orange,
            ),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: cartItemCount,
              isLabelVisible: cartItemCount > 0,
              backgroundColor: CustomerTheme.orange,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: CustomerTheme.orange,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
