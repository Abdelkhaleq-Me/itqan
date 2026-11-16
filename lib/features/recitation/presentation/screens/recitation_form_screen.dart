import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/core/utils/error_helpers.dart';
import 'package:itqan/core/widgets/app_error_view.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/features/attendance/data/attendance_repository.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/recitation/data/recitations_repository.dart';
import 'package:itqan/features/recitation/domain/models/grade_scale.dart';
import 'package:itqan/features/recitation/domain/models/recitation_kind.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/recitation/presentation/widgets/ayah_range_picker.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class RecitationFormScreen extends ConsumerStatefulWidget {
  final String studentId;
  final String classId;
  final String? studentName;
  final String? existingRecitationId;

  const RecitationFormScreen({
    super.key,
    required this.studentId,
    required this.classId,
    this.studentName,
    this.existingRecitationId,
  });

  @override
  ConsumerState<RecitationFormScreen> createState() =>
      _RecitationFormScreenState();
}

class _RecitationFormScreenState extends ConsumerState<RecitationFormScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  late RecitationKind _kind;
  late int _fromAyahId;
  late int _toAyahId;
  GradeScale _grade = GradeScale.excellent;
  int _mistakes = 0;
  int _hesitations = 0;
  final _noteController = TextEditingController();

  DateTime _sessionDate = DatePeriodHelper.schoolToday();
  int _session = 1;
  bool _isEditable = true;
  int _editWindowDays = 3;

  @override
  void initState() {
    super.initState();
    _kind = RecitationKind.newRecitation;
    _fromAyahId = 1;
    _toAyahId = 1;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initFormData();
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _initFormData() async {
    setState(() => _isLoading = true);
    final repo = ref.read(recitationsRepositoryProvider);
    final quranRepo = await ref.read(quranInitProvider.future);
    final profile = ref.read(authNotifierProvider).profile;
    final isAdmin = profile?.role == UserRole.admin;

    try {
      _editWindowDays = await repo.fetchEditWindowDays();

      if (widget.existingRecitationId != null) {
        // Edit Mode: fetch existing recitation
        final existing = await repo.fetchRecitationById(
          widget.existingRecitationId!,
        );
        if (existing != null) {
          _sessionDate = existing.sessionDate;
          _session = existing.session;
          _kind = existing.kind;
          _fromAyahId = existing.fromAyahId;
          _toAyahId = existing.toAyahId;
          _grade = existing.grade;
          _mistakes = existing.mistakes;
          _hesitations = existing.hesitations;
          _noteController.text = existing.note ?? '';

          _isEditable = isAttendanceEditable(
            sessionDate: _sessionDate,
            isAdmin: isAdmin,
            editWindowDays: _editWindowDays,
          );
        }
      } else {
        // Create Mode: auto-suggest starting from student's last position!
        final lastNewAyah = await repo.fetchStudentLastNewAyahId(
          widget.studentId,
        );

        if (lastNewAyah != null) {
          if (lastNewAyah < quranRepo.totalAyahs) {
            _fromAyahId = lastNewAyah + 1;
          } else {
            _fromAyahId = quranRepo.totalAyahs;
          }
        } else {
          _fromAyahId = 1;
        }

        // Suggest the end of the current thumn
        final currentThumn = quranRepo.getAyahById(_fromAyahId).thumn;
        final thumnRange = quranRepo.getThumnRange(currentThumn);
        _toAyahId = thumnRange.$2;

        _sessionDate = DatePeriodHelper.schoolToday();
        _isEditable = true;
      }

      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        setState(() {
          _isLoading = false;
          _errorMessage = l10n != null
              ? ErrorHelpers.mapDatabaseError(e, l10n)
              : e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  Future<void> _save() async {
    if (!_isEditable || _isSaving) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;

    if (_fromAyahId < 1 || _toAyahId > 6214 || _fromAyahId > _toAyahId) {
      setState(() => _errorMessage = l10n.invalidAyahRangeError);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(recitationsRepositoryProvider);
      final model = RecitationModel(
        id: widget.existingRecitationId ?? '',
        studentId: widget.studentId,
        classId: widget.classId,
        sessionDate: _sessionDate,
        session: _session,
        kind: _kind,
        fromAyahId: _fromAyahId,
        toAyahId: _toAyahId,
        grade: _grade,
        mistakes: _mistakes,
        hesitations: _hesitations,
        note: _noteController.text.trim().isNotEmpty
            ? _noteController.text.trim()
            : null,
      );

      if (widget.existingRecitationId != null) {
        await repo.updateRecitation(model);
      } else {
        await repo.createRecitation(model);
      }

      if (mounted) {
        AppSnackBar.showSuccess(
          context,
          message: widget.existingRecitationId != null
              ? l10n.recitationUpdatedSuccess
              : l10n.recitationSavedSuccess,
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        final errorMsg = ErrorHelpers.mapDatabaseError(e, l10n);
        setState(() {
          _isSaving = false;
          _errorMessage = errorMsg;
        });
        AppSnackBar.showTopErrorWithRetry(
          context,
          message: errorMsg,
          onRetry: _save,
        );
      }
    }
  }

  Future<void> _deleteRecitation() async {
    if (widget.existingRecitationId == null || !_isEditable || _isSaving) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmDeleteRecitationTitle),
        content: Text(l10n.confirmDeleteRecitationMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.deleteRecitation),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _isSaving = true;
        _errorMessage = null;
      });

      try {
        final repo = ref.read(recitationsRepositoryProvider);
        await repo.deleteRecitation(widget.existingRecitationId!);

        if (mounted) {
          AppSnackBar.showSuccess(
            context,
            message: l10n.recitationDeletedSuccess,
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          final errorMsg = ErrorHelpers.mapDatabaseError(e, l10n);
          setState(() {
            _isSaving = false;
            _errorMessage = errorMsg;
          });
          AppSnackBar.showTopErrorWithRetry(
            context,
            message: errorMsg,
            onRetry: _deleteRecitation,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final quranAsync = ref.watch(quranInitProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingRecitationId != null
              ? l10n.editRecitationTitle
              : l10n.recitationTitle,
        ),
        actions: [
          if (widget.existingRecitationId != null && _isEditable)
            IconButton(
              iconSize: 22,
              tooltip: l10n.deleteRecitation,
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
              onPressed: _isSaving ? null : _deleteRecitation,
            ),
        ],
      ),
      body: quranAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => AppErrorView(
          error: err,
          title: 'خطأ في تحميل بيانات المصحف',
          onRetry: () => ref.refresh(quranInitProvider),
        ),
        data: (quranRepo) {
          if (_isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Student Name Banner
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? theme.colorScheme.surfaceContainerHigh
                                : AppTheme.primaryGreen.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? theme.colorScheme.outlineVariant
                                  : AppTheme.primaryGreen.withValues(
                                      alpha: 0.2,
                                    ),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: isDark
                                    ? theme.colorScheme.primaryContainer
                                    : AppTheme.primaryGreen,
                                child: Icon(
                                  Icons.person_rounded,
                                  color: isDark
                                      ? theme.colorScheme.onPrimaryContainer
                                      : Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.studentName ?? 'الطالب',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Edit Window Notice
                        if (!_isEditable)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF3E260A)
                                  : Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFFD97706)
                                          .withValues(alpha: 0.5)
                                    : Colors.amber.shade400,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.lock_clock_rounded,
                                  color: isDark
                                      ? const Color(0xFFFFB74D)
                                      : Colors.amber.shade900,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.recitationEditWindowExpired(
                                      _editWindowDays,
                                    ),
                                    style: TextStyle(
                                      color: isDark
                                          ? const Color(0xFFFFE082)
                                          : Colors.amber.shade900,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Error Banner
                        if (_errorMessage != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.absentDarkContainer
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFFEF5350)
                                          .withValues(alpha: 0.5)
                                    : Colors.red.shade300,
                              ),
                            ),
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFFFB4AB)
                                    : Colors.red.shade900,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                        // 1. Recitation Kind Chips
                        Text(
                          l10n.recitationKindLabel,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildKindChip(
                              RecitationKind.newRecitation,
                              l10n.recitationKindNew,
                            ),
                            const SizedBox(width: 8),
                            _buildKindChip(
                              RecitationKind.nearReview,
                              l10n.recitationKindNearReview,
                            ),
                            const SizedBox(width: 8),
                            _buildKindChip(
                              RecitationKind.farReview,
                              l10n.recitationKindFarReview,
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // 2. Ayah Range Picker
                        AyahRangePicker(
                          quranRepo: quranRepo,
                          initialFromAyahId: _fromAyahId,
                          initialToAyahId: _toAyahId,
                          enabled: _isEditable,
                          onRangeChanged: (newFrom, newTo) {
                            setState(() {
                              _fromAyahId = newFrom;
                              _toAyahId = newTo;
                            });
                          },
                        ),

                        const SizedBox(height: 20),

                        // 3. GRADE SCALE BUTTONS (5 Large Buttons for 1-Tap Grade)
                        Text(
                          l10n.gradeLabel,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildGradeScaleSelector(),

                        const SizedBox(height: 20),

                        // 4. Mistakes and Hesitations Steppers
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isCompact = constraints.maxWidth < 320;
                            if (isCompact) {
                              return Column(
                                children: [
                                  _buildCounterCard(
                                    label: l10n.mistakesLabel,
                                    value: _mistakes,
                                    color: Colors.red.shade700,
                                    onDecrement: _mistakes > 0 && _isEditable
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _mistakes--);
                                          }
                                        : null,
                                    onIncrement: _isEditable
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _mistakes++);
                                          }
                                        : null,
                                  ),
                                  const SizedBox(height: 10),
                                  _buildCounterCard(
                                    label: l10n.hesitationsLabel,
                                    value: _hesitations,
                                    color: Colors.orange.shade800,
                                    onDecrement: _hesitations > 0 && _isEditable
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _hesitations--);
                                          }
                                        : null,
                                    onIncrement: _isEditable
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _hesitations++);
                                          }
                                        : null,
                                  ),
                                ],
                              );
                            }

                            return Row(
                              children: [
                                Expanded(
                                  child: _buildCounterCard(
                                    label: l10n.mistakesLabel,
                                    value: _mistakes,
                                    color: Colors.red.shade700,
                                    onDecrement: _mistakes > 0 && _isEditable
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _mistakes--);
                                          }
                                        : null,
                                    onIncrement: _isEditable
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _mistakes++);
                                          }
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildCounterCard(
                                    label: l10n.hesitationsLabel,
                                    value: _hesitations,
                                    color: Colors.orange.shade800,
                                    onDecrement: _hesitations > 0 && _isEditable
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _hesitations--);
                                          }
                                        : null,
                                    onIncrement: _isEditable
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _hesitations++);
                                          }
                                        : null,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // 5. Notes
                        TextField(
                          controller: _noteController,
                          maxLines: 2,
                          enabled: _isEditable,
                          decoration: InputDecoration(
                            labelText: l10n.notesLabel,
                            hintText:
                                'ملاحظات حول جودة الحفظ أو أحكام التجويد...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Sticky Bottom Save Button (Tap 2 in Common Case)
                if (_isEditable)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? theme.colorScheme.surface : Colors.white,
                      border: isDark
                          ? Border(
                              top: BorderSide(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.35 : 0.08,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(Icons.check_circle_outline_rounded),
                      label: Text(
                        _isSaving ? l10n.savingRecitation : l10n.saveRecitation,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildKindChip(RecitationKind kind, String label) {
    final isSelected = _kind == kind;
    return Expanded(
      child: ChoiceChip(
        label: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
              maxLines: 1,
            ),
          ),
        ),
        selected: isSelected,
        onSelected: _isEditable
            ? (val) {
                if (val) {
                  HapticFeedback.selectionClick();
                  setState(() => _kind = kind);
                }
              }
            : null,
      ),
    );
  }

  Widget _buildGradeScaleSelector() {
    final dynamicScores = ref.watch(gradeScaleScoresProvider);
    return Column(
      children: [
        Row(
          children: [
            _buildGradeButton(
              GradeScale.excellent,
              GradeScale.excellent.resolveScore(dynamicScores),
            ),
            const SizedBox(width: 8),
            _buildGradeButton(
              GradeScale.veryGood,
              GradeScale.veryGood.resolveScore(dynamicScores),
            ),
            const SizedBox(width: 8),
            _buildGradeButton(
              GradeScale.good,
              GradeScale.good.resolveScore(dynamicScores),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildGradeButton(
              GradeScale.acceptable,
              GradeScale.acceptable.resolveScore(dynamicScores),
            ),
            const SizedBox(width: 8),
            _buildGradeButton(
              GradeScale.weak,
              GradeScale.weak.resolveScore(dynamicScores),
            ),
          ],
        ),
      ],
    );
  }

  Color _getDarkGradeLabelColor(GradeScale grade) {
    switch (grade) {
      case GradeScale.excellent:
        return const Color(0xFF81C784);
      case GradeScale.veryGood:
        return const Color(0xFF4DB6AC);
      case GradeScale.good:
        return const Color(0xFF64B5F6);
      case GradeScale.acceptable:
        return const Color(0xFFFFB74D);
      case GradeScale.weak:
        return const Color(0xFFE57373);
    }
  }

  Color _getDarkGradeBorder(GradeScale grade) {
    switch (grade) {
      case GradeScale.excellent:
        return const Color(0xFF81C784);
      case GradeScale.veryGood:
        return const Color(0xFF4DB6AC);
      case GradeScale.good:
        return const Color(0xFF64B5F6);
      case GradeScale.acceptable:
        return const Color(0xFFFFB74D);
      case GradeScale.weak:
        return const Color(0xFFEF5350);
    }
  }

  Widget _buildGradeButton(GradeScale grade, int resolvedScore) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = _grade == grade;

    final Color buttonBg;
    final Color borderColor;
    final Color labelColor;
    final Color scoreColor;

    if (isDark) {
      if (isSelected) {
        buttonBg = grade.color;
        borderColor = _getDarkGradeBorder(grade);
        labelColor = Colors.white;
        scoreColor = Colors.white.withValues(alpha: 0.85);
      } else {
        buttonBg = theme.colorScheme.surfaceContainerHigh;
        borderColor = grade.color.withValues(alpha: 0.45);
        labelColor = _getDarkGradeLabelColor(grade);
        scoreColor = theme.colorScheme.onSurfaceVariant;
      }
    } else {
      buttonBg = isSelected ? grade.color : grade.backgroundColor;
      borderColor = isSelected
          ? grade.color
          : grade.color.withValues(alpha: 0.35);
      labelColor = isSelected ? Colors.white : grade.color;
      scoreColor = isSelected
          ? Colors.white.withValues(alpha: 0.85)
          : Colors.grey.shade700;
    }

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _isEditable
            ? () {
                HapticFeedback.lightImpact();
                setState(() => _grade = grade);
              }
            : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: buttonBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: isSelected ? 2.5 : 1),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: (isDark ? borderColor : grade.color).withValues(
                        alpha: 0.35,
                      ),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  grade.labelAr,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$resolvedScore د',
                  style: TextStyle(
                    color: scoreColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCounterCard({
    required String label,
    required int value,
    required Color color,
    required VoidCallback? onDecrement,
    required VoidCallback? onIncrement,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveNumberColor = isDark
        ? (color == Colors.red.shade700
              ? const Color(0xFFEF5350)
              : const Color(0xFFFFB74D))
        : color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHigh
            : AppTheme.surfaceWarm,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? theme.colorScheme.outlineVariant
              : Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  iconSize: 20,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: AppTouchTargets.minTarget,
                    minHeight: AppTouchTargets.minTarget,
                  ),
                  onPressed: onDecrement,
                  icon: const Icon(Icons.remove_rounded),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '$value',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: effectiveNumberColor,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  iconSize: 20,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: AppTouchTargets.minTarget,
                    minHeight: AppTouchTargets.minTarget,
                  ),
                  onPressed: onIncrement,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
