import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/features/attendance/domain/models/attendance_status.dart';

/// Interactive attendance chip for the 4 states:
/// حاضر ✓ green, غائب ✕ red, متأخر ⏱ amber, بعذر ℹ blue.
/// Always displays icon + label, supports cycling on tap with haptic feedback,
/// and guarantees a touch target >= 48dp.
class AttendanceChip extends StatelessWidget {
  final AttendanceStatus status;
  final ValueChanged<AttendanceStatus>? onStatusChanged;
  final bool isEditable;
  final bool isLarge;

  const AttendanceChip({
    super.key,
    required this.status,
    this.onStatusChanged,
    this.isEditable = true,
    this.isLarge = false,
  });

  void _handleTap() {
    if (!isEditable || onStatusChanged == null) return;
    HapticFeedback.lightImpact();
    onStatusChanged!(status.next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (color, bgColor, icon, label) = _resolveStatusDetails(status, isDark);

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: isLarge
            ? AppTouchTargets.primaryTarget
            : AppTouchTargets.minTarget,
        minWidth: 72,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadii.md,
          onTap: isEditable ? _handleTap : null,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            padding: EdgeInsets.symmetric(
              horizontal: isLarge ? AppSpacing.md : AppSpacing.sm + 2,
              vertical: isLarge ? AppSpacing.sm : AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: AppRadii.md,
              border: Border.all(
                color: color.withValues(alpha: isDark ? 0.45 : 0.35),
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: isLarge ? 20 : 18, color: color),
                const SizedBox(width: AppSpacing.xs + 2),
                Text(
                  label,
                  style:
                      (isLarge
                              ? theme.textTheme.titleMedium
                              : theme.textTheme.labelLarge)
                          ?.copyWith(color: color, fontWeight: FontWeight.bold),
                ),
                if (isEditable && onStatusChanged != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.sync_rounded,
                    size: 13,
                    color: color.withValues(alpha: 0.6),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  (Color, Color, IconData, String) _resolveStatusDetails(
    AttendanceStatus status,
    bool isDark,
  ) {
    switch (status) {
      case AttendanceStatus.present:
        return (
          AppColors.present,
          isDark ? AppColors.presentDarkContainer : AppColors.presentLight,
          Icons.check_circle_rounded,
          'حاضر',
        );
      case AttendanceStatus.absent:
        return (
          AppColors.absent,
          isDark ? AppColors.absentDarkContainer : AppColors.absentLight,
          Icons.cancel_rounded,
          'غائب',
        );
      case AttendanceStatus.late:
        return (
          AppColors.late,
          isDark ? AppColors.lateDarkContainer : AppColors.lateLight,
          Icons.schedule_rounded,
          'متأخر',
        );
      case AttendanceStatus.excused:
        return (
          AppColors.excused,
          isDark ? AppColors.excusedDarkContainer : AppColors.excusedLight,
          Icons.info_rounded,
          'بعذر',
        );
    }
  }
}
