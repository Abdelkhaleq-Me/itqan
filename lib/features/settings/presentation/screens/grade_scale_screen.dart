import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/core/widgets/app_error_view.dart';
import 'package:itqan/features/settings/domain/models/grade_scale_model.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class GradeScaleScreen extends ConsumerStatefulWidget {
  const GradeScaleScreen({super.key});

  @override
  ConsumerState<GradeScaleScreen> createState() => _GradeScaleScreenState();
}

class _GradeScaleScreenState extends ConsumerState<GradeScaleScreen> {
  Future<void> _editGradeLevel(
    BuildContext context,
    GradeScaleModel grade,
    AppLocalizations l10n,
  ) async {
    final updated = await showDialog<GradeScaleModel>(
      context: context,
      builder: (ctx) => _EditGradeDialog(grade: grade),
    );

    if (!mounted) return;

    if (updated != null) {
      try {
        await ref.read(gradeScaleProvider.notifier).updateGrade(updated);
        if (context.mounted) {
          AppSnackBar.showSuccess(
            context,
            message: l10n.gradeScaleSavedSuccess,
          );
        }
      } catch (e) {
        if (context.mounted) {
          AppSnackBar.showTopError(
            context,
            message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gradesAsync = ref.watch(gradeScaleProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gradeScaleTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(gradeScaleProvider.notifier).refresh(),
          ),
        ],
      ),
      body: gradesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => AppErrorView(
          error: err,
          onRetry: () => ref.read(gradeScaleProvider.notifier).refresh(),
        ),
        data: (grades) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          final colorScheme = theme.colorScheme;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: grades.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (ctx, idx) {
              final g = grades[idx];
              final isPassing = g.isPassing;

              final scoreBgColor = isPassing
                  ? (isDark
                        ? colorScheme.primaryContainer
                        : AppTheme.primaryGreen.withValues(alpha: 0.1))
                  : (isDark
                        ? colorScheme.errorContainer
                        : Colors.red.withValues(alpha: 0.1));

              final scoreTextColor = isPassing
                  ? (isDark ? colorScheme.primary : AppTheme.primaryGreenDark)
                  : (isDark ? colorScheme.error : Colors.red.shade700);

              final cardBorderColor = isPassing
                  ? (isDark
                        ? colorScheme.primary.withValues(alpha: 0.35)
                        : AppTheme.primaryGreen.withValues(alpha: 0.3))
                  : (isDark
                        ? colorScheme.error.withValues(alpha: 0.35)
                        : Colors.red.withValues(alpha: 0.3));

              final badgeBgColor = isPassing
                  ? (isDark
                        ? colorScheme.primaryContainer.withValues(alpha: 0.8)
                        : AppTheme.primaryGreen.withValues(alpha: 0.15))
                  : (isDark
                        ? colorScheme.errorContainer.withValues(alpha: 0.8)
                        : Colors.red.withValues(alpha: 0.15));

              final badgeTextColor = isPassing
                  ? (isDark ? colorScheme.primary : AppTheme.primaryGreenDark)
                  : (isDark ? colorScheme.error : Colors.red.shade700);

              return Card(
                elevation: 0,
                color: isDark ? colorScheme.surfaceContainerHigh : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: cardBorderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: scoreBgColor,
                        child: Text(
                          g.score.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: scoreTextColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  g.labelAr,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeBgColor,
                                    border: Border.all(
                                      color: isDark
                                          ? badgeTextColor.withValues(
                                              alpha: 0.4,
                                            )
                                          : Colors.transparent,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isPassing
                                        ? l10n.gradePassingStatus
                                        : l10n.gradeNeedsRetestStatus,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: badgeTextColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.gradeTechnicalCodeAndOrder(
                                g.code,
                                g.sortOrder,
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_rounded),
                        color: colorScheme.onSurfaceVariant,
                        tooltip: l10n.editTooltip,
                        onPressed: () => _editGradeLevel(context, g, l10n),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EditGradeDialog extends StatefulWidget {
  final GradeScaleModel grade;

  const _EditGradeDialog({required this.grade});

  @override
  State<_EditGradeDialog> createState() => _EditGradeDialogState();
}

class _EditGradeDialogState extends State<_EditGradeDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _scoreController;
  late bool _isPassing;

  @override
  void initState() {
    super.initState();
    _scoreController = TextEditingController(
      text: widget.grade.score.toString(),
    );
    _isPassing = widget.grade.isPassing;
  }

  @override
  void dispose() {
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      backgroundColor: isDark ? colorScheme.surfaceContainerHigh : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.stars_rounded, color: Colors.amber),
          const SizedBox(width: 8),
          Text(
            l10n.editGradeLevelTitle(widget.grade.labelAr),
            style: TextStyle(color: colorScheme.onSurface),
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _scoreController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.minScoreLabel,
                hintText: '0 - 100',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return l10n.enterScorePrompt;
                }
                final num = int.tryParse(val.trim());
                if (num == null || num < 0 || num > 100) {
                  return l10n.scoreRangeError;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.isPassingLabel,
                style: TextStyle(color: colorScheme.onSurface),
              ),
              value: _isPassing,
              activeThumbColor: isDark ? colorScheme.primary : Colors.white,
              activeTrackColor: isDark
                  ? colorScheme.primaryContainer
                  : AppTheme.primaryGreen,
              onChanged: (v) => setState(() => _isPassing = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: isDark
                ? colorScheme.primary
                : AppTheme.primaryGreen,
            foregroundColor: isDark ? colorScheme.onPrimary : Colors.white,
          ),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final score = int.parse(_scoreController.text.trim());
              Navigator.of(
                context,
              ).pop(widget.grade.copyWith(score: score, isPassing: _isPassing));
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
