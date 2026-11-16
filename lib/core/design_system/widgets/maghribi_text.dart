import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';

/// Renders authentic Maghrebi Mabsut calligraphy with bold nib pen weight
class MaghribiText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final double strokeWidth;
  final TextAlign textAlign;
  final double height;

  const MaghribiText({
    super.key,
    required this.text,
    required this.fontSize,
    required this.color,
    this.strokeWidth = 0.85,
    this.textAlign = TextAlign.center,
    this.height = 1.4,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outlined stroke giving thicker calligraphy weight
        Text(
          text,
          textAlign: textAlign,
          style: TextStyle(
            fontFamily: AppTypography.fontFamilyMaghribi,
            fontSize: fontSize,
            height: height,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..strokeCap = StrokeCap.round
              ..color = color,
          ),
        ),
        // Solid fill
        Text(
          text,
          textAlign: textAlign,
          style: TextStyle(
            fontFamily: AppTypography.fontFamilyMaghribi,
            fontSize: fontSize,
            height: height,
            color: color,
          ),
        ),
      ],
    );
  }
}
