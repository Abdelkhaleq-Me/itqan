import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';

/// An original Islamic geometric 8-pointed star (octagram) logo mark
/// drawn purely in code using [CustomPainter].
class BrandLogo extends StatelessWidget {
  final double size;
  final Color? color;
  final Color? accentColor;
  final bool showOuterGlow;

  const BrandLogo({
    super.key,
    this.size = 64.0,
    this.color,
    this.accentColor,
    this.showOuterGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = color ?? theme.colorScheme.primary;
    final secondaryAccent = accentColor ?? AppColors.gold;

    return CustomPaint(
      size: Size(size, size),
      painter: _OctagramLogoPainter(
        primaryColor: primaryColor,
        accentColor: secondaryAccent,
        showGlow: showOuterGlow,
      ),
    );
  }
}

class _OctagramLogoPainter extends CustomPainter {
  final Color primaryColor;
  final Color accentColor;
  final bool showGlow;

  _OctagramLogoPainter({
    required this.primaryColor,
    required this.accentColor,
    required this.showGlow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    if (showGlow) {
      final glowPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0);
      canvas.drawCircle(center, radius * 0.85, glowPaint);
    }

    // Outer interlocking squares (8-pointed star)
    final fillPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final starPath = _createOctagramPath(center, radius * 0.95, radius * 0.72);
    canvas.drawPath(starPath, fillPaint);

    // Inner gold outline contour
    final strokePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, size.width * 0.035)
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final innerStarPath = _createOctagramPath(
      center,
      radius * 0.78,
      radius * 0.58,
    );
    canvas.drawPath(innerStarPath, strokePaint);

    // Center focal circle
    final centerCirclePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(center, radius * 0.22, centerCirclePaint);

    final centerDotPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(center, radius * 0.12, centerDotPaint);
  }

  Path _createOctagramPath(
    Offset center,
    double outerRadius,
    double innerRadius,
  ) {
    final path = Path();
    const points = 8;
    const step = math.pi / points;

    for (int i = 0; i < points * 2; i++) {
      final r = (i % 2 == 0) ? outerRadius : innerRadius;
      final angle = i * step - (math.pi / 2);
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _OctagramLogoPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.showGlow != showGlow;
  }
}

/// A faint tessellated Islamic geometric pattern (<= 8% opacity)
/// decorating headers and prominent card surfaces.
class BrandTessellationDecoration extends StatelessWidget {
  final Widget child;
  final Color? patternColor;
  final double opacity;

  const BrandTessellationDecoration({
    super.key,
    required this.child,
    this.patternColor,
    this.opacity = 0.06, // strictly <= 0.08
  });

  @override
  Widget build(BuildContext context) {
    final color = patternColor ?? Colors.white;

    return CustomPaint(
      foregroundPainter: _TessellationPainter(
        color: color.withValues(alpha: opacity.clamp(0.0, 0.08)),
      ),
      child: child,
    );
  }
}

class _TessellationPainter extends CustomPainter {
  final Color color;

  _TessellationPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;

    const gridSize = 48.0;
    final cols = (size.width / gridSize).ceil() + 1;
    final rows = (size.height / gridSize).ceil() + 1;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final cx = c * gridSize;
        final cy = r * gridSize;

        // Draw small interlocking diamond and star motif
        final rect = Rect.fromCenter(
          center: Offset(cx, cy),
          width: 24,
          height: 24,
        );
        canvas.drawRect(rect, paint);

        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(const Rect.fromLTWH(-12, -12, 24, 24), paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TessellationPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
