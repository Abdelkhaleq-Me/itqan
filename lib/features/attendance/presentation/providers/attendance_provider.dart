import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/attendance/data/attendance_repository.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/attendance/domain/models/attendance_status.dart';
import 'package:itqan/features/attendance/domain/models/attendance_summary.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';

class AttendanceState {
  final String? classId;
  final DateTime date;
  final int session;
  final List<StudentModel> students;
  final Map<String, AttendanceStatus> statuses;
  final Map<String, String?> notes;
  final Map<String, String> existingRecordIds;
  final int editWindowDays;
  final bool isLoading;
  final bool isSaving;
  final bool isModified;
  final String? errorMessage;
  final bool isAdmin;

  const AttendanceState({
    this.classId,
    required this.date,
    this.session = 1,
    this.students = const [],
    this.statuses = const {},
    this.notes = const {},
    this.existingRecordIds = const {},
    this.editWindowDays = 3,
    this.isLoading = false,
    this.isSaving = false,
    this.isModified = false,
    this.errorMessage,
    this.isAdmin = false,
  });

  bool get isEditable => isAttendanceEditable(
    sessionDate: date,
    isAdmin: isAdmin,
    editWindowDays: editWindowDays,
  );

  AttendanceSummary get summary =>
      AttendanceSummary.fromStatuses(statuses.values);

  AttendanceState copyWith({
    String? classId,
    bool clearClassId = false,
    DateTime? date,
    int? session,
    List<StudentModel>? students,
    Map<String, AttendanceStatus>? statuses,
    Map<String, String?>? notes,
    Map<String, String>? existingRecordIds,
    int? editWindowDays,
    bool? isLoading,
    bool? isSaving,
    bool? isModified,
    String? errorMessage,
    bool? isAdmin,
  }) {
    return AttendanceState(
      classId: clearClassId ? null : (classId ?? this.classId),
      date: date ?? this.date,
      session: session ?? this.session,
      students: students ?? this.students,
      statuses: statuses ?? this.statuses,
      notes: notes ?? this.notes,
      existingRecordIds: existingRecordIds ?? this.existingRecordIds,
      editWindowDays: editWindowDays ?? this.editWindowDays,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isModified: isModified ?? this.isModified,
      errorMessage: errorMessage,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}

class AttendanceNotifier extends StateNotifier<AttendanceState> {
  final AttendanceRepository _attendanceRepo;
  final StudentsRepository _studentsRepo;
  final Ref _ref;

  int _requestSeq = 0;

  AttendanceNotifier(this._attendanceRepo, this._studentsRepo, this._ref)
    : super(
        AttendanceState(
          date: DatePeriodHelper.schoolToday(),
          isAdmin:
              _ref.read(authNotifierProvider).profile?.role == UserRole.admin,
        ),
      );

  Future<void> initialize({
    String? classId,
    DateTime? date,
    int session = 1,
  }) async {
    final seq = ++_requestSeq;
    final candidateDate = date ?? state.date;
    final effectiveDate = DateTime(
      candidateDate.year,
      candidateDate.month,
      candidateDate.day,
    );

    final isAdmin =
        _ref.read(authNotifierProvider).profile?.role == UserRole.admin;

    state = state.copyWith(
      classId: classId,
      clearClassId: classId == null,
      date: effectiveDate,
      session: session,
      isLoading: true,
      isAdmin: isAdmin,
    );

    try {
      final (editDays, rawStudents, records) = await (
        _attendanceRepo.fetchEditWindowDays(),
        _studentsRepo.fetchStudents(
          classId: classId,
          status: StudentStatus.active,
        ),
        _attendanceRepo.fetchClassAttendance(
          classId: classId,
          date: effectiveDate,
          session: session,
        ),
      ).wait;

      if (seq != _requestSeq || !mounted) return;

      // Filter out students without an assigned class for database consistency
      final students = rawStudents.where((s) => s.classId != null).toList();

      final Map<String, AttendanceStatus> newStatuses = {};
      final Map<String, String?> newNotes = {};
      final Map<String, String> newRecordIds = {};

      final recordsByStudentId = {for (final r in records) r.studentId: r};

      for (final student in students) {
        final existing = recordsByStudentId[student.id];
        if (existing != null) {
          newStatuses[student.id] = existing.status;
          newNotes[student.id] = existing.note;
          if (existing.id.isNotEmpty) {
            newRecordIds[student.id] = existing.id;
          }
        } else {
          // Default unrecorded students to present for quick 1-tap workflow
          newStatuses[student.id] = AttendanceStatus.present;
          newNotes[student.id] = null;
        }
      }

      state = state.copyWith(
        students: students,
        statuses: newStatuses,
        notes: newNotes,
        existingRecordIds: newRecordIds,
        editWindowDays: editDays,
        isLoading: false,
        isModified: false,
      );
    } catch (e) {
      if (seq != _requestSeq || !mounted) return;
      final msg = NetworkErrorMapper.toArabicMessage(e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  /// Single-tap status toggle: present -> absent -> late -> excused -> present
  void toggleStatus(String studentId) {
    if (!state.isEditable) return;

    final currentStatus = state.statuses[studentId] ?? AttendanceStatus.present;
    final nextStatus = currentStatus.next;

    final updated = Map<String, AttendanceStatus>.from(state.statuses);
    updated[studentId] = nextStatus;

    state = state.copyWith(statuses: updated, isModified: true);
  }

  void setStatus(String studentId, AttendanceStatus status) {
    if (!state.isEditable) return;

    final updated = Map<String, AttendanceStatus>.from(state.statuses);
    updated[studentId] = status;

    state = state.copyWith(statuses: updated, isModified: true);
  }

  /// Mark all students as present with a single tap
  void setAllPresent() {
    if (!state.isEditable) return;

    final updated = <String, AttendanceStatus>{};
    for (final s in state.students) {
      updated[s.id] = AttendanceStatus.present;
    }

    state = state.copyWith(statuses: updated, isModified: true);
  }

  void setNote(String studentId, String? note) {
    if (!state.isEditable) return;

    final updated = Map<String, String?>.from(state.notes);
    updated[studentId] = note;

    state = state.copyWith(notes: updated, isModified: true);
  }

  Future<void> changeDate(DateTime newDate) async {
    final schoolToday = DatePeriodHelper.schoolToday();
    final normalized = DateTime(newDate.year, newDate.month, newDate.day);
    if (normalized.isAfter(schoolToday)) {
      // Future dates are forbidden for attendance recording or evaluation
      return;
    }

    await initialize(
      classId: state.classId,
      date: normalized,
      session: state.session,
    );
  }

  Future<void> changeSession(int newSession) async {
    await initialize(
      classId: state.classId,
      date: state.date,
      session: newSession,
    );
  }

  Future<bool> saveAttendance() async {
    if (!state.isEditable || state.isSaving || state.students.isEmpty) {
      return false;
    }

    final today = DatePeriodHelper.schoolToday();
    final targetDate = DateTime(
      state.date.year,
      state.date.month,
      state.date.day,
    );
    if (targetDate.isAfter(today)) {
      state = state.copyWith(
        errorMessage: 'لا يمكن تسجيل أو تقييم الحضور لتاريخ في المستقبل',
      );
      return false;
    }

    state = state.copyWith(isSaving: true);

    try {
      final recordsToUpsert = <AttendanceModel>[];

      for (final student in state.students) {
        final status = state.statuses[student.id] ?? AttendanceStatus.present;
        final note = state.notes[student.id];
        final recordId = state.existingRecordIds[student.id] ?? '';

        recordsToUpsert.add(
          AttendanceModel(
            id: recordId,
            studentId: student.id,
            classId: student.classId ?? state.classId ?? '',
            sessionDate: state.date,
            session: state.session,
            status: status,
            note: note,
          ),
        );
      }

      await _attendanceRepo.batchUpsertAttendance(recordsToUpsert);
      if (!mounted) return false;

      state = state.copyWith(isSaving: false, isModified: false);

      // Refresh to ensure IDs are updated
      await initialize(
        classId: state.classId,
        date: state.date,
        session: state.session,
      );

      return true;
    } catch (e) {
      if (!mounted) return false;
      final msg = NetworkErrorMapper.toArabicMessage(e);
      state = state.copyWith(isSaving: false, errorMessage: msg);
      return false;
    }
  }

  Future<bool> deleteStudentAttendance(String studentId) async {
    final recordId = state.existingRecordIds[studentId];
    if (recordId == null || !state.isEditable || state.isSaving) {
      return false;
    }

    state = state.copyWith(isSaving: true);

    try {
      await _attendanceRepo.deleteAttendance(recordId);
      if (!mounted) return false;

      // Refresh to ensure IDs are updated
      await initialize(
        classId: state.classId,
        date: state.date,
        session: state.session,
      );

      if (!mounted) return false;
      state = state.copyWith(isSaving: false, isModified: false);
      return true;
    } catch (e) {
      if (!mounted) return false;
      final msg = NetworkErrorMapper.toArabicMessage(e);
      state = state.copyWith(isSaving: false, errorMessage: msg);
      return false;
    }
  }
}

final attendanceProvider =
    StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) {
      final attendanceRepo = ref.watch(attendanceRepositoryProvider);
      final studentsRepo = ref.watch(studentsRepositoryProvider);
      return AttendanceNotifier(attendanceRepo, studentsRepo, ref);
    });
