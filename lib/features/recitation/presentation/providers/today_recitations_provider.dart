import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/attendance/data/attendance_repository.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/recitation/data/recitations_repository.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';

class StudentTodayItem {
  final StudentModel student;
  final AttendanceModel? attendance;
  final List<RecitationModel> recitations;

  const StudentTodayItem({
    required this.student,
    this.attendance,
    this.recitations = const [],
  });

  RecitationModel? get latestRecitation =>
      recitations.isNotEmpty ? recitations.first : null;

  /// للتوافق الخلفي مع الشاشات والاختبارات القائمة
  RecitationModel? get recitation => latestRecitation;

  bool get hasRecited => recitations.isNotEmpty;
}

class TodayClassState {
  final String? classId;
  final DateTime date;
  final List<StudentTodayItem> items;
  final bool isLoading;
  final String? errorMessage;

  const TodayClassState({
    this.classId,
    required this.date,
    this.items = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  int get totalStudents => items.length;
  int get recitedCount => items.where((i) => i.hasRecited).length;
  int get remainingCount => totalStudents - recitedCount;
  int get presentCount => items
      .where(
        (i) =>
            i.attendance?.status.code == 'present' ||
            i.attendance?.status.code == 'late',
      )
      .length;

  TodayClassState copyWith({
    String? classId,
    DateTime? date,
    List<StudentTodayItem>? items,
    bool? isLoading,
    String? errorMessage,
  }) {
    return TodayClassState(
      classId: classId ?? this.classId,
      date: date ?? this.date,
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class TodayRecitationsNotifier extends StateNotifier<TodayClassState> {
  final StudentsRepository _studentsRepo;
  final RecitationsRepository _recitationsRepo;
  final AttendanceRepository _attendanceRepo;
  int _requestSeq = 0;

  TodayRecitationsNotifier(
    this._studentsRepo,
    this._recitationsRepo,
    this._attendanceRepo,
  ) : super(TodayClassState(date: DatePeriodHelper.schoolToday()));

  Future<void> load({
    required String classId,
    DateTime? date,
    bool silent = false,
  }) async {
    final seq = ++_requestSeq;
    final effectiveDate = date ?? state.date;
    final hasExistingData = state.items.isNotEmpty && state.classId == classId;

    state = state.copyWith(
      classId: classId,
      date: effectiveDate,
      isLoading: !hasExistingData && !silent,
    );

    try {
      final (students, recitations, attendanceList) = await (
        _studentsRepo.fetchStudents(
          classId: classId,
          status: StudentStatus.active,
        ),
        _recitationsRepo.fetchRecitations(
          classId: classId,
          date: effectiveDate,
        ),
        _attendanceRepo.fetchClassAttendance(
          classId: classId,
          date: effectiveDate,
        ),
      ).wait;

      if (seq != _requestSeq || !mounted) return;

      final recitationsByStudent = <String, List<RecitationModel>>{};
      for (final r in recitations) {
        recitationsByStudent.putIfAbsent(r.studentId, () => []).add(r);
      }

      final attendanceByStudent = {
        for (final a in attendanceList) a.studentId: a,
      };

      final items = students.map((s) {
        return StudentTodayItem(
          student: s,
          attendance: attendanceByStudent[s.id],
          recitations: recitationsByStudent[s.id] ?? const [],
        );
      }).toList();

      // Sort unrecited students first
      items.sort((a, b) {
        if (!a.hasRecited && b.hasRecited) return -1;
        if (a.hasRecited && !b.hasRecited) return 1;
        return a.student.fullName.compareTo(b.student.fullName);
      });

      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      if (seq != _requestSeq || !mounted) return;
      final msg = NetworkErrorMapper.toArabicMessage(e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  Future<void> refresh() async {
    if (state.classId != null) {
      await load(classId: state.classId!, date: state.date);
    }
  }
}

final todayRecitationsProvider =
    StateNotifierProvider<TodayRecitationsNotifier, TodayClassState>((ref) {
      final studentsRepo = ref.watch(studentsRepositoryProvider);
      final recitationsRepo = ref.watch(recitationsRepositoryProvider);
      final attendanceRepo = ref.watch(attendanceRepositoryProvider);
      return TodayRecitationsNotifier(
        studentsRepo,
        recitationsRepo,
        attendanceRepo,
      );
    });
