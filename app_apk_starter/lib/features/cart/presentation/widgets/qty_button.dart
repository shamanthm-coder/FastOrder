import 'package:flutter/material.dart';

class QtyButton extends StatelessWidget {
  const QtyButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 34,
    this.radius = 12,
    this.bg = const Color(0xFF22212A),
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
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }
}
