import 'package:flutter/material.dart';

/// Crisp geometric LinkedIn "in" monogram icon replacing generic briefcase glyphs.
class LinkedInGlyph extends StatelessWidget {
  const LinkedInGlyph({
    super.key,
    required this.color,
    this.size = 18,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * 0.22),
        ),
        child: Text(
          'in',
          style: TextStyle(
            fontSize: size * 0.62,
            fontWeight: FontWeight.w800,
            height: 1,
            letterSpacing: -0.4,
            color: color.computeLuminance() > 0.45
                ? const Color(0xFF07090F)
                : Colors.white,
          ),
        ),
      ),
    );
  }
}
