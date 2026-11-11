import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';

/// Reusable Card component with tonal elevation, 1dp subtle border,
/// customizable padding, and an optional subtle press-scale motion.
class AppCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final BorderRadius? borderRadius;
  final bool enablePressScale;
  final Clip clipBehavior;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.color,
    this.borderColor,
    this.borderRadius,
    this.enablePressScale = true,
    this.clipBehavior = Clip.antiAlias,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap != null && widget.enablePressScale) {
      setState(() => _isPressed = true);
    }
  }

  void _handleTapUp(TapUpDetails _) {
    if (widget.onTap != null && widget.enablePressScale) {
      setState(() => _isPressed = false);
    }
  }

  void _handleTapCancel() {
    if (widget.onTap != null && widget.enablePressScale) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final effectiveRadius = widget.borderRadius ?? AppRadii.lg;

    final cardContent = Container(
      decoration: BoxDecoration(
        color: widget.color ?? theme.cardTheme.color,
        borderRadius: effectiveRadius,
        border: Border.all(
          color: widget.borderColor ?? theme.colorScheme.outline,
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: effectiveRadius,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );

    if (widget.onTap == null || !widget.enablePressScale || disableAnimations) {
      return cardContent;
    }

    return AnimatedScale(
      scale: _isPressed ? 0.98 : 1.0,
      duration: AppDurations.fast,
      curve: Curves.easeInOut,
      child: cardContent,
    );
  }
}
