import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class CustomerTheme {
  static const ivory = Color(0xFFFAF6EE);
  static const paper = Color(0xFFFFFBF5);
  static const sand = Color(0xFFF4E8D8);
  static const border = Color(0xFFE5D4BF);
  static const ink = Color(0xFF211D19);
  static const muted = Color(0xFF66584D);
  static const orange = Color(0xFFAC3B14);
  static const green = Color(0xFF32733B);

  static final data = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: ivory,
    colorScheme: ColorScheme.fromSeed(
      seedColor: orange,
      primary: orange,
      onPrimary: Colors.white,
      surface: ivory,
      onSurface: ink,
      onSurfaceVariant: muted,
      outlineVariant: border,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: ivory,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
  );
}

class CustomerWordmark extends StatelessWidget {
  const CustomerWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w800,
      fontStyle: FontStyle.italic,
    );
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.room_service_outlined,
          color: CustomerTheme.orange,
          size: 30,
        ),
        SizedBox(width: 8),
        Text.rich(
          TextSpan(
            style: style,
            children: [
              TextSpan(
                text: 'Fast',
                style: TextStyle(color: CustomerTheme.ink),
              ),
              TextSpan(
                text: 'Order',
                style: TextStyle(color: CustomerTheme.orange),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
