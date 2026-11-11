import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';

/// User and student avatar supporting network images, deterministic initials fallback,
/// Hero animations, and optional status indicator badges.
class Avatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double radius;
  final String? heroTag;
  final Widget? badge;
  final VoidCallback? onTap;

  const Avatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 24.0,
    this.heroTag,
    this.badge,
    this.onTap,
  });

  String _getInitials(String input) {
    final clean = input.trim();
    if (clean.isEmpty) return '—';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      final first = parts[0].isNotEmpty ? parts[0].substring(0, 1) : '';
      final second = parts[1].isNotEmpty ? parts[1].substring(0, 1) : '';
      return '$first$second';
    }
    return clean.substring(0, clean.length >= 2 ? 2 : 1);
  }

  Color _getDeterministicColor(String input) {
    const palette = [
      Color(0xFF1B5E20), // Emerald
      Color(0xFF00796B), // Teal
      Color(0xFF1565C0), // Royal Blue
      Color(0xFF6A1B9A), // Purple
      Color(0xFFB71C1C), // Deep Crimson
      Color(0xFFC8973E), // Sacred Gold
      Color(0xFFD97706), // Amber
      Color(0xFF2E7D32), // Forest Green
    ];
    final hash = input.codeUnits.fold<int>(0, (prev, elem) => prev + elem);
    return palette[hash % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor = _getDeterministicColor(name);
    final initials = _getInitials(name);

    Widget avatarWidget = CircleAvatar(
      radius: radius,
      backgroundColor: effectiveColor,
      backgroundImage: (imageUrl != null && imageUrl!.isNotEmpty)
          ? NetworkImage(imageUrl!)
          : null,
      child: (imageUrl == null || imageUrl!.isEmpty)
          ? Text(
              initials,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontWeight: FontWeight.bold,
                fontSize: radius * 0.85,
                color: Colors.white,
              ),
            )
          : null,
    );

    if (heroTag != null) {
      avatarWidget = Hero(tag: heroTag!, child: avatarWidget);
    }

    if (badge != null) {
      avatarWidget = Stack(
        clipBehavior: Clip.none,
        children: [
          avatarWidget,
          PositionedDirectional(bottom: 0, end: 0, child: badge!),
        ],
      );
    }

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: avatarWidget);
    }

    return avatarWidget;
  }
}
