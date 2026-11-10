import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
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
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                'حدث خطأ: $err',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.retry),
                onPressed: () {
                  ref
                      .read(studentProfileProvider(widget.studentId).notifier)
                      .refresh();
                },
              ),
            ],
          ),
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
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 28,
                                      backgroundColor: AppTheme.primaryGreen
                                          .withValues(alpha: 0.12),
                                      foregroundColor:
                                          AppTheme.primaryGreenDark,
                                      child: Text(
                                        s.studentNo > 0
                                            ? '#${s.studentNo}'
                                            : 'ط',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.fullName,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.primaryGreen
                                                      .withValues(alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  s.className ??
                                                      'غير معین في حلقة',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppTheme
                                                        .primaryGreenDark,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              _buildStatusBadge(s.status.label),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Action: Promote button
                                    FilledButton.tonalIcon(
                                      style: FilledButton.styleFrom(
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
                                          ref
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
                              ],
                            ),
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
                      labelColor: AppTheme.primaryGreenDark,
                      unselectedLabelColor: Colors.grey.shade600,
                      indicatorColor: AppTheme.primaryGreen,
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
                _buildOverviewTab(context, s, p, q, l10n),
                _buildMapTab(context, state.memorizedRanges),
                _buildQualityTab(context, q, l10n),
                _buildRecitationsTab(context, state.recitations, l10n),
                _buildAttendanceTab(context, state.attendance, l10n),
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
  ) {
    final repo = ref.watch(quranRepositoryProvider);
    String lastPositionStr = '—';
    if (p?.lastNewAyahId != null && repo.isInitialized) {
      lastPositionStr = repo.formatAyahWithSurah(p.lastNewAyahId!);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Warsh Memorization Progress Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.bookmark_added_rounded,
                        color: AppTheme.primaryGreen,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.memorizationProgress,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
                          Colors.teal.shade800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMetricTile(
                          '${p?.memorizedThumns ?? 0}',
                          l10n.memorizedThumns,
                          Colors.indigo.shade800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMetricTile(
                          '${p?.memorizedAyahs ?? 0}',
                          l10n.memorizedAyahs,
                          Colors.blueGrey.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${l10n.pagesTouched}: ${p?.pagesTouched ?? 0} صفحة',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        '${l10n.overallQualityTier}: ${q?.qualityTier ?? '—'}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreenDark,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Icon(
                        Icons.my_location_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${l10n.lastRecitedAyah}: $lastPositionStr',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Guardian & Personal Details Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.studentInfoCard,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow('ولي الأمر', s.guardianName ?? '—'),
                  _buildDetailRow('هاتف الولي', s.guardianPhone ?? '—'),
                  _buildDetailRow(
                    'تاريخ التسجيل',
                    s.enrolledOn != null
                        ? DatePeriodHelper.formatArabic(s.enrolledOn!)
                        : '—',
                  ),
                  _buildDetailRow(
                    'تاريخ الميلاد',
                    s.birthDate != null
                        ? DatePeriodHelper.formatArabic(s.birthDate!)
                        : '—',
                  ),
                  if (s.notes != null && s.notes!.isNotEmpty)
                    _buildDetailRow('ملاحظات', s.notes!),
                ],
              ),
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
            'تتبع أسبوعي لمعدل الحفظ والتقييم مع الأخطاء والترددات',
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
    AppLocalizations l10n,
  ) {
    final repo = ref.watch(quranRepositoryProvider);

    if (recitations.isEmpty) {
      return const Center(child: Text('لا توجد تسميعات مسجلة بعد'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: recitations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, idx) {
        final r = recitations[idx];
        String rangeStr = '${r.fromAyahId} - ${r.toAyahId}';
        if (repo.isInitialized) {
          rangeStr = repo.formatAyahRange(r.fromAyahId, r.toAyahId);
        }

        return Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DatePeriodHelper.formatArabic(r.sessionDate),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    _buildGradeBadge(r.grade.labelAr, r.grade.score),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  rangeStr,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      r.kind.labelAr,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'أخطاء: ${r.mistakes} • تردد: ${r.hesitations}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                if (r.note != null && r.note!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'ملاحظة: ${r.note}',
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttendanceTab(
    BuildContext context,
    List<AttendanceModel> attendance,
    AppLocalizations l10n,
  ) {
    if (attendance.isEmpty) {
      return const Center(child: Text('لا توجد سجلات حضور'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: attendance.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (ctx, idx) {
        final a = attendance[idx];
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            dense: true,
            title: Text(
              DatePeriodHelper.formatArabic(a.sessionDate),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: a.note != null && a.note!.isNotEmpty
                ? Text(a.note!)
                : null,
            trailing: _buildAttendanceStatusChip(
              a.status.labelAr,
              a.status.code,
            ),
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Notes Header & Add Note Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ملاحظات المعلمين والإدارة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                'لا توجد ملاحظات مدونة',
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
                            n.authorName ?? 'معلم',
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
                'لم ينتقل الطالب بين الحلقات بعد',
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
                  leading: const Icon(
                    Icons.swap_horiz_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                  title: Text(
                    l10n.promotedFromTo(
                      h.fromClassName ?? 'غير محدد',
                      h.toClassName ?? 'غير محدد',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    'بتاريخ ${DatePeriodHelper.formatArabic(h.movedAt)} ${h.movedByName != null ? '• بواسطة ${h.movedByName}' : ''}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  void _showAddNoteDialog(BuildContext context, AppLocalizations l10n) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.addNoteTitle),
          content: TextField(
            controller: textController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: l10n.noteBodyHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
              ),
              onPressed: () async {
                final text = textController.text.trim();
                if (text.isNotEmpty) {
                  Navigator.of(ctx).pop();
                  await ref
                      .read(studentProfileProvider(widget.studentId).notifier)
                      .addNote(text);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.noteAddedSuccess),
                        backgroundColor: AppTheme.primaryGreen,
                      ),
                    );
                  }
                }
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricTile(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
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
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.blue.shade800,
        ),
      ),
    );
  }

  Widget _buildGradeBadge(String label, int score) {
    Color color = AppTheme.primaryGreen;
    if (score < 60) {
      color = Colors.red.shade700;
    } else if (score < 80) {
      color = Colors.amber.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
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

  Widget _buildAttendanceStatusChip(String label, String status) {
    Color color = AppTheme.primaryGreen;
    if (status == 'absent') color = Colors.red.shade700;
    if (status == 'late') color = Colors.orange.shade800;
    if (status == 'excused') color = Colors.blue.shade700;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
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
