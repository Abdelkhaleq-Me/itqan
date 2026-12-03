import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_card.dart';
import 'package:itqan/core/design_system/widgets/empty_state.dart';
import 'package:itqan/core/design_system/widgets/error_state.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/settings/presentation/providers/settings_provider.dart';
import 'package:itqan/features/students/presentation/providers/student_profile_provider.dart';
import 'package:itqan/features/students/presentation/screens/promote_students_dialog.dart';
import 'package:itqan/features/students/presentation/widgets/memorization_map_grid.dart';
import 'package:itqan/features/students/presentation/widgets/student_quality_chart.dart';
import 'package:itqan/l10n/app_localizations.dart';

class StudentProfileScreen extends ConsumerStatefulWidget {
  final String studentId;

  const StudentProfileScreen({super.key, required this.studentId});

  @override
  ConsumerState<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final profileAsync = ref.watch(studentProfileProvider(widget.studentId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.studentProfileTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.refresh,
            onPressed: () {
              ref
                  .read(studentProfileProvider(widget.studentId).notifier)
                  .refresh();
            },
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ErrorState(
          message: NetworkErrorMapper.toArabicMessage(err, l10n: l10n),
          onRetry: () {
            ref
                .read(studentProfileProvider(widget.studentId).notifier)
                .refresh();
          },
        ),
        data: (state) {
          final s = state.student;
          final p = state.progress;
          final q = state.quality;

          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Profile Banner Card
                        AppCard(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: colorScheme.primary.withValues(
                                  alpha: isDark ? 0.2 : 0.12,
                                ),
                                foregroundColor: colorScheme.primary,
                                child: Text(
                                  s.studentNo > 0 ? '#${s.studentNo}' : 'ط',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.fullName,
                                      style: AppTypography.titleMedium.copyWith(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colorScheme.primary
                                                .withValues(
                                                  alpha: isDark ? 0.2 : 0.1,
                                                ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            s.className ??
                                                l10n.notAssignedToClass,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: colorScheme.primary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildStatusBadge(
                                          s.status.label,
                                          colorScheme,
                                          isDark,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Action: Promote button
                              FilledButton.tonalIcon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: colorScheme.primary
                                      .withValues(alpha: isDark ? 0.25 : 0.12),
                                  foregroundColor: colorScheme.primary,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.arrow_upward_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  l10n.promoteAction,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onPressed: () async {
                                  final changed = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => PromoteStudentsDialog(
                                      studentIds: [s.id],
                                      studentName: s.fullName,
                                      currentClassId: s.classId,
                                    ),
                                  );
                                  if (changed == true) {
                                    await ref
                                        .read(
                                          studentProfileProvider(
                                            widget.studentId,
                                          ).notifier,
                                        )
                                        .refresh();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabBarDelegate(
                    TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      labelColor: colorScheme.primary,
                      unselectedLabelColor: colorScheme.onSurfaceVariant,
                      indicatorColor: colorScheme.primary,
                      indicatorWeight: 3,
                      tabs: [
                        Tab(text: l10n.tabOverview),
                        Tab(text: l10n.tabMemorizationMap),
                        Tab(text: l10n.tabQualityChart),
                        Tab(text: l10n.tabRecitations),
                        Tab(text: l10n.tabAttendance),
                        Tab(text: l10n.tabNotesAndHistory),
                      ],
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(context, s, p, q, l10n, colorScheme, isDark),
                _buildMapTab(context, state.memorizedRanges),
                _buildQualityTab(context, q, l10n),
                _buildRecitationsTab(
                  context,
                  state.recitations,
                  s.fullName,
                  l10n,
                  colorScheme,
                  isDark,
                ),
                _buildAttendanceTab(
                  context,
                  state.attendance,
                  l10n,
                  colorScheme,
                  isDark,
                ),
                _buildNotesAndHistoryTab(
                  context,
                  state.notes,
                  state.history,
                  l10n,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewTab(
    BuildContext context,
    dynamic s,
    dynamic p,
    dynamic q,
    AppLocalizations l10n,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    final repo = ref.watch(quranRepositoryProvider);
    String lastPositionStr = '—';
    if (p?.lastNewAyahId != null &&
        p!.lastNewAyahId! >= 1 &&
        p.lastNewAyahId! <= 6214 &&
        repo.isInitialized) {
      lastPositionStr = repo.formatAyahWithSurah(p.lastNewAyahId!);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Warsh Memorization Progress Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.bookmark_added_rounded,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.memorizationProgress,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        '${p?.memorizedHizbs ?? 0}',
                        l10n.memorizedHizbs,
                        isDark ? const Color(0xFF80CBC4) : Colors.teal.shade800,
                        colorScheme,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricTile(
                        '${p?.memorizedThumns ?? 0}',
                        l10n.memorizedThumns,
                        isDark
                            ? const Color(0xFF9FA8DA)
                            : Colors.indigo.shade800,
                        colorScheme,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricTile(
                        '${p?.memorizedAyahs ?? 0}',
                        l10n.memorizedAyahs,
                        isDark
                            ? const Color(0xFFB0BEC5)
                            : Colors.blueGrey.shade800,
                        colorScheme,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${l10n.pagesTouched}: ${l10n.pagesCountLabel(p?.pagesTouched ?? 0)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${l10n.overallQualityTier}: ${q?.qualityTier ?? '—'}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                Divider(height: 24, color: colorScheme.outlineVariant),
                Row(
                  children: [
                    Icon(
                      Icons.my_location_rounded,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${l10n.lastRecitedAyah}: $lastPositionStr',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Guardian & Personal Details Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.studentInfoCard,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                  l10n.guardianLabel,
                  s.guardianName ?? '—',
                  colorScheme,
                ),
                _buildDetailRow(
                  l10n.guardianPhone,
                  s.guardianPhone ?? '—',
                  colorScheme,
                ),
                _buildDetailRow(
                  l10n.enrollmentDate,
                  s.enrolledOn != null
                      ? DatePeriodHelper.formatArabic(s.enrolledOn!)
                      : '—',
                  colorScheme,
                ),
                _buildDetailRow(
                  l10n.birthDate,
                  s.birthDate != null
                      ? DatePeriodHelper.formatArabic(s.birthDate!)
                      : '—',
                  colorScheme,
                ),
                if (s.notes != null && s.notes!.isNotEmpty)
                  _buildDetailRow(l10n.notes, s.notes!, colorScheme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapTab(BuildContext context, List<(int, int)> memorizedRanges) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: MemorizationMapGrid(memorizedRanges: memorizedRanges),
    );
  }

  Widget _buildQualityTab(
    BuildContext context,
    dynamic q,
    AppLocalizations l10n,
  ) {
    if (q == null || q.weeks.isEmpty) {
      return Center(child: Text(l10n.noDataAvailable));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.chartWeeksTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.chartWeeksSubtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          StudentQualityChart(weeks: q.weeks),
        ],
      ),
    );
  }

  Widget _buildRecitationsTab(
    BuildContext context,
    List<RecitationModel> recitations,
    String studentName,
    AppLocalizations l10n,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    final repo = ref.watch(quranRepositoryProvider);

    if (recitations.isEmpty) {
      return EmptyState(
        icon: Icons.record_voice_over_outlined,
        title: l10n.emptyRecitationHistory,
        subtitle: l10n.emptyRecitationHistorySubtitle,
      );
    }

    final dynamicScores = ref.watch(gradeScaleScoresProvider);

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: recitations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, idx) {
        final r = recitations[idx];
        final resolvedScore = r.grade.resolveScore(dynamicScores);
        String rangeStr = '${r.fromAyahId} - ${r.toAyahId}';
        if (repo.isInitialized) {
          rangeStr = repo.formatAyahRange(r.fromAyahId, r.toAyahId);
        }

        return AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DatePeriodHelper.formatArabic(r.sessionDate),
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildGradeBadge(
                        r.grade.labelAr,
                        resolvedScore,
                        colorScheme,
                        isDark,
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.edit_note_rounded, size: 20),
                        tooltip: l10n.editRecitationTitle,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: AppTouchTargets.minTarget,
                          minHeight: AppTouchTargets.minTarget,
                        ),
                        onPressed: () async {
                          final encodedName = Uri.encodeComponent(studentName);
                          final res = await context.push(
                            '/recitations/edit/${r.id}?studentId=${widget.studentId}&classId=${r.classId}&studentName=$encodedName',
                          );
                          if (res == true && mounted) {
                            ref.invalidate(
                              studentProfileProvider(widget.studentId),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                rangeStr,
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    r.kind.labelAr,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.mistakesAndHesitationsParam(r.mistakes, r.hesitations),
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (r.note != null && r.note!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.noteWithPrefix(r.note!),
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttendanceTab(
    BuildContext context,
    List<AttendanceModel> attendance,
    AppLocalizations l10n,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    if (attendance.isEmpty) {
      return EmptyState(
        icon: Icons.how_to_reg_outlined,
        title: l10n.emptyAttendanceHistory,
        subtitle: l10n.emptyAttendanceHistorySubtitle,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: attendance.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (ctx, idx) {
        final a = attendance[idx];
        return AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DatePeriodHelper.formatArabic(a.sessionDate),
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    if (a.note != null && a.note!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        a.note!,
                        style: AppTypography.bodySmall.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _buildAttendanceStatusChip(
                a.status.labelAr,
                a.status.code,
                colorScheme,
                isDark,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotesAndHistoryTab(
    BuildContext context,
    List<dynamic> notes,
    List<dynamic> history,
    AppLocalizations l10n,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Notes Header & Add Note Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.notesSectionTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              FilledButton.icon(
                icon: const Icon(Icons.add_comment_rounded, size: 16),
                label: Text(l10n.addNote, style: const TextStyle(fontSize: 12)),
                onPressed: () => _showAddNoteDialog(context, l10n),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (notes.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              child: Text(
                l10n.noNotesYet,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            )
          else
            ...notes.map((n) {
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            n.authorName ?? l10n.defaultTeacherAuthor,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            DatePeriodHelper.formatArabic(n.createdAt),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(n.body, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),

          // Class History Timeline
          Text(
            l10n.classHistoryTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          if (history.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              child: Text(
                l10n.studentNoClassTransferHistory,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            )
          else
            ...history.map((h) {
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.swap_horiz_rounded,
                    color: colorScheme.primary,
                  ),
                  title: Text(
                    l10n.promotedFromTo(
                      h.fromClassName ?? l10n.unspecifiedClass,
                      h.toClassName ?? l10n.unspecifiedClass,
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    h.movedByName != null
                        ? l10n.transferDateWithAuthor(
                            DatePeriodHelper.formatArabic(h.movedAt),
                            h.movedByName!,
                          )
                        : l10n.transferDateOnly(
                            DatePeriodHelper.formatArabic(h.movedAt),
                          ),
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _showAddNoteDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => const _AddStudentNoteDialog(),
    );

    if (!mounted) return;

    if (text != null && text.isNotEmpty) {
      await ref
          .read(studentProfileProvider(widget.studentId).notifier)
          .addNote(text);
      if (context.mounted) {
        final theme = Theme.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.noteAddedSuccess),
            backgroundColor: theme.colorScheme.primary,
          ),
        );
      }
    }
  }

  Widget _buildMetricTile(
    String value,
    String label,
    Color color,
    ColorScheme colorScheme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label, ColorScheme colorScheme, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildGradeBadge(
    String label,
    int score,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    Color color = isDark ? const Color(0xFF81C784) : AppColors.present;
    if (score < 60) {
      color = isDark ? const Color(0xFFEF5350) : AppColors.absent;
    } else if (score < 80) {
      color = isDark ? const Color(0xFFFFB74D) : AppColors.late;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label ($score)',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildAttendanceStatusChip(
    String label,
    String status,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    Color color = isDark ? const Color(0xFF81C784) : AppColors.present;
    if (status == 'absent') {
      color = isDark ? const Color(0xFFEF5350) : AppColors.absent;
    } else if (status == 'late') {
      color = isDark ? const Color(0xFFFFB74D) : AppColors.late;
    } else if (status == 'excused') {
      color = isDark ? const Color(0xFF64B5F6) : AppColors.excused;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) {
    return oldDelegate.tabBar != tabBar;
  }
}

class _AddStudentNoteDialog extends StatefulWidget {
  const _AddStudentNoteDialog();

  @override
  State<_AddStudentNoteDialog> createState() => _AddStudentNoteDialogState();
}

class _AddStudentNoteDialogState extends State<_AddStudentNoteDialog> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(l10n.addNoteTitle),
      content: TextField(
        controller: _textController,
        maxLines: 4,
        autofocus: true,
        decoration: InputDecoration(
          hintText: l10n.noteBodyHint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
          ),
          onPressed: () {
            final text = _textController.text.trim();
            if (text.isNotEmpty) {
              Navigator.of(context).pop(text);
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
