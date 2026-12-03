import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/features/recitation/domain/models/grade_scale.dart';
import 'package:itqan/l10n/app_localizations.dart';

/// Large, ergonomic selection tile for the 5-step recitation grading scale.
class GradeTile extends StatelessWidget {
  final GradeScale grade;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool isCompact;
  final int? dynamicScore;

  const GradeTile({
    super.key,
    required this.grade,
    this.isSelected = false,
    this.onTap,
    this.isCompact = false,
    this.dynamicScore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (color, icon) = _getGradeStyle(grade);
    final effectiveScore = dynamicScore ?? grade.score;
    final bgColor = isSelected
        ? (isDark
              ? color.withValues(alpha: 0.28)
              : color.withValues(alpha: 0.14))
        : (isDark
              ? theme.colorScheme.surfaceContainerHigh
              : theme.colorScheme.surface);

    final borderColor = isSelected ? color : theme.colorScheme.outline;
    final l10n = AppLocalizations.of(context);
    final scoreText =
        l10n?.gradeScoreLabel(effectiveScore) ?? '$effectiveScore درجة';

    return Semantics(
      selected: isSelected,
      button: true,
      label: '${grade.labelAr}، $scoreText',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadii.lg,
          onTap: () {
            if (onTap != null) {
              HapticFeedback.selectionClick();
              onTap!();
            }
          },
          child: AnimatedContainer(
            duration: AppDurations.fast,
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? AppSpacing.sm : AppSpacing.md,
              vertical: isCompact ? AppSpacing.xs + 2 : AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: AppRadii.lg,
              border: Border.all(
                color: borderColor,
                width: isSelected ? 2.0 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: isCompact ? 32 : 40,
                  height: isCompact ? 32 : 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.3 : 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: isCompact ? 18 : 22, color: color),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        grade.labelAr,
                        style:
                            (isCompact
                                    ? theme.textTheme.titleMedium
                                    : theme.textTheme.titleLarge)
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? color
                                      : theme.colorScheme.onSurface,
                                ),
                      ),
                      Text(
                        scoreText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: color,
                    size: isCompact ? 20 : 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (Color, IconData) _getGradeStyle(GradeScale grade) {
    switch (grade) {
      case GradeScale.excellent:
        return (AppColors.goldDark, Icons.military_tech_rounded);
      case GradeScale.veryGood:
        return (AppColors.gradeVeryGood, Icons.verified_rounded);
      case GradeScale.good:
        return (AppColors.gradeGood, Icons.thumb_up_rounded);
      case GradeScale.acceptable:
        return (AppColors.gradeAcceptable, Icons.done_all_rounded);
      case GradeScale.weak:
        return (AppColors.gradeWeak, Icons.refresh_rounded);
    }
  }
}
