import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Kannada script with a readable font (Noto Sans Kannada).
class KannadaText extends StatelessWidget {
  const KannadaText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      style: GoogleFonts.notoSansKannada(
        fontSize: style?.fontSize ?? 12,
        fontWeight: style?.fontWeight ?? FontWeight.w500,
        color: style?.color,
        height: style?.height ?? 1.2,
      ),
    );
  }
}
