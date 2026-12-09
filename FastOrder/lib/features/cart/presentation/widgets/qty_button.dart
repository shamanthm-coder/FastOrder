import 'package:flutter/material.dart';

import '../../../../core/theme/customer_theme.dart';

class QtyButton extends StatelessWidget {
  const QtyButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 34,
    this.radius = 12,
    this.bg = CustomerTheme.sand,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double radius;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: CustomerTheme.border),
          ),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: CustomerTheme.ink, size: 18),
          ),
        ),
      ),
    );
  }
}
