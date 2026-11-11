import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final formKey = GlobalKey<FormState>();
    final scoreController = TextEditingController(text: grade.score.toString());
    bool isPassing = grade.isPassing;

    final updated = await showDialog<GradeScaleModel>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  const Icon(Icons.stars_rounded, color: Colors.amber),
                  const SizedBox(width: 8),
                  Text('تعديل مستوى: ${grade.labelAr}'),
                ],
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: scoreController,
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
                          return 'يرجى إدخال الدرجة';
                        }
                        final num = int.tryParse(val.trim());
                        if (num == null || num < 0 || num > 100) {
                          return 'الدرجة يجب أن تكون بين 0 و 100';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.isPassingLabel),
                      value: isPassing,
                      activeTrackColor: AppTheme.primaryGreen,
                      onChanged: (v) => setDialogState(() => isPassing = v),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(null),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final score = int.parse(scoreController.text.trim());
                      Navigator.of(
                        ctx,
                      ).pop(grade.copyWith(score: score, isPassing: isPassing));
                    }
                  },
                  child: Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );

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
          AppSnackBar.showTopError(context, message: e.toString());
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
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: grades.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (ctx, idx) {
              final g = grades[idx];
              final isPassing = g.isPassing;

              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isPassing
                        ? AppTheme.primaryGreen.withValues(alpha: 0.3)
                        : Colors.red.withValues(alpha: 0.3),
                  ),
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
                        backgroundColor: isPassing
                            ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                            : Colors.red.withValues(alpha: 0.1),
                        child: Text(
                          g.score.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isPassing
                                ? AppTheme.primaryGreenDark
                                : Colors.red.shade700,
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
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isPassing
                                        ? AppTheme.primaryGreen.withValues(
                                            alpha: 0.15,
                                          )
                                        : Colors.red.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isPassing ? 'ناجح' : 'يحتاج إعادة',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isPassing
                                          ? AppTheme.primaryGreenDark
                                          : Colors.red.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'الرمز التقني: ${g.code} · الترتيب: ${g.sortOrder}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_rounded),
                        tooltip: 'تعديل',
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
