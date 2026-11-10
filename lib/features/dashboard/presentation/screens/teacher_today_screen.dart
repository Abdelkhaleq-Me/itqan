import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:itqan/app/router/app_routes.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/recitation/presentation/providers/today_recitations_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

class TeacherTodayScreen extends ConsumerStatefulWidget {
  const TeacherTodayScreen({super.key});

  @override
  ConsumerState<TeacherTodayScreen> createState() => _TeacherTodayScreenState();
}

class _TeacherTodayScreenState extends ConsumerState<TeacherTodayScreen> {
  String? _selectedClassId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() {
    final classesState = ref.read(classesNotifierProvider);
    final classes = classesState.value ?? [];

    if (_selectedClassId == null && classes.isNotEmpty) {
      _selectedClassId = classes.first.id;
    }

    if (_selectedClassId != null) {
      ref
          .read(todayRecitationsProvider.notifier)
          .load(classId: _selectedClassId!);
    }
  }

  void _onClassChanged(String newClassId) {
    if (newClassId != _selectedClassId) {
      setState(() => _selectedClassId = newClassId);
      ref.read(todayRecitationsProvider.notifier).load(classId: newClassId);
    }
  }

  Future<void> _refresh() async {
    if (_selectedClassId != null) {
      await ref.read(todayRecitationsProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);
    final profile = authState.profile;
    final classesState = ref.watch(classesNotifierProvider);
    final classes = classesState.value ?? [];
    final todayState = ref.watch(todayRecitationsProvider);
    final quranRepo = ref.watch(quranRepositoryProvider);

    final dateFormat = DateFormat('EEEE d MMMM yyyy', 'ar');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherTodayTitle),
        actions: [
          IconButton(
            tooltip: l10n.logout,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              ref.read(authNotifierProvider.notifier).signOut();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Welcome & Date Banner
                      Card(
                        color: AppTheme.secondaryGreen.withValues(alpha: 0.08),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 24,
                                backgroundColor: AppTheme.secondaryGreen,
                                child: Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.welcomeUser(
                                        profile?.fullName ?? l10n.roleTeacher,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryGreenDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      dateFormat.format(DateTime.now()),
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Class Selector (Chips if multiple classes, per SPEC.md: "تبديل بين طبقتيه")
                      if (classes.length > 1) ...[
                        Row(
                          children: classes
                              .map(
                                (c) => Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: ChoiceChip(
                                    label: Text(
                                      c.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    selected: _selectedClassId == c.id,
                                    onSelected: (selected) {
                                      if (selected) {
                                        _onClassChanged(c.id);
                                      }
                                    },
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Today's Metrics Bar
                      Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              title: 'الحاضرون',
                              value: '${todayState.presentCount}',
                              icon: Icons.check_circle_outline_rounded,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricCard(
                              title: 'سُمّع اليوم',
                              value: '${todayState.recitedCount}',
                              icon: Icons.record_voice_over_rounded,
                              color: Colors.teal.shade700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricCard(
                              title: 'المتبقون',
                              value: '${todayState.remainingCount}',
                              icon: Icons.pending_actions_rounded,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Quick Take Attendance Card
                      Card(
                        elevation: 0.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            final classId =
                                _selectedClassId ??
                                (classes.isNotEmpty ? classes.first.id : null);
                            await context.push(
                              classId != null
                                  ? '${AppRoutes.attendance}?classId=$classId'
                                  : AppRoutes.attendance,
                            );
                            _refresh();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryGreen.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.how_to_reg_rounded,
                                    color: AppTheme.primaryGreen,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.takeAttendanceCardTitle,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryGreenDark,
                                        ),
                                      ),
                                      Text(
                                        l10n.takeAttendanceCardSubtitle,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Section Header: Today's Recitations Roster
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.todayRecitationsTitle,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreenDark,
                            ),
                          ),
                          Text(
                            '${todayState.recitedCount} / ${todayState.totalStudents}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              // Student List
              if (todayState.isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (todayState.errorMessage != null)
                SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 48,
                            color: Colors.red.shade400,
                          ),
                          const SizedBox(height: 8),
                          Text(todayState.errorMessage!),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _refresh,
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (todayState.items.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Text(
                      l10n.noStudentsInClass,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final item = todayState.items[index];
                      final student = item.student;
                      final recitation = item.recitation;
                      final hasRecited = item.hasRecited;

                      String rangeText = '';
                      if (hasRecited && quranRepo.isInitialized) {
                        try {
                          rangeText = quranRepo.formatAyahRange(
                            recitation!.fromAyahId,
                            recitation.toAyahId,
                          );
                        } catch (_) {}
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 0.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: hasRecited
                                ? Colors.green.shade100
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              // Student Order
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: hasRecited
                                      ? Colors.green.shade50
                                      : AppTheme.surfaceWarm,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: hasRecited
                                        ? AppTheme.primaryGreen
                                        : Colors.grey.shade800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Student Details & Recitation Status
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.fullName,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryGreenDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    if (hasRecited) ...[
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: recitation!
                                                  .grade
                                                  .backgroundColor,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${recitation.grade.labelAr} (${recitation.grade.score} د)',
                                              style: TextStyle(
                                                color: recitation.grade.color,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          if (rangeText.isNotEmpty) ...[
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                rangeText,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade700,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ] else ...[
                                      Text(
                                        l10n.notRecitedToday,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              // Action: Recite or Edit Button (>= 48dp)
                              if (!hasRecited)
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.primaryGreen,
                                    minimumSize: const Size(96, 44),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                  onPressed: () async {
                                    final classId =
                                        _selectedClassId ??
                                        student.classId ??
                                        '';
                                    final res = await context.push(
                                      '${AppRoutes.recitationNew}?studentId=${student.id}&classId=$classId&studentName=${Uri.encodeComponent(student.fullName)}',
                                    );
                                    if (res == true) {
                                      _refresh();
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.record_voice_over_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    l10n.startRecitation,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              else
                                IconButton(
                                  tooltip: l10n.editRecitationTitle,
                                  iconSize: 22,
                                  icon: const Icon(
                                    Icons.edit_note_rounded,
                                    color: AppTheme.primaryGreen,
                                  ),
                                  onPressed: () async {
                                    final classId =
                                        _selectedClassId ??
                                        student.classId ??
                                        '';
                                    final res = await context.push(
                                      '/recitations/edit/${recitation!.id}?studentId=${student.id}&classId=$classId&studentName=${Uri.encodeComponent(student.fullName)}',
                                    );
                                    if (res == true) {
                                      _refresh();
                                    }
                                  },
                                ),
                            ],
                          ),
                        ),
                      );
                    }, childCount: todayState.items.length),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
