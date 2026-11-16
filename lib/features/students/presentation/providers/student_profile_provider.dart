import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';
import 'package:itqan/features/students/data/student_profile_repository.dart';
import 'package:itqan/features/students/domain/models/student_history_model.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_note_model.dart';
import 'package:itqan/features/students/domain/models/student_progress_model.dart';
import 'package:itqan/features/students/domain/models/student_quality_model.dart';

class StudentProfileState {
  final StudentModel student;
  final StudentProgressModel? progress;
  final StudentQualityModel? quality;
  final List<StudentHistoryModel> history;
  final List<StudentNoteModel> notes;
  final List<AttendanceModel> attendance;
  final List<RecitationModel> recitations;
  final List<(int, int)> memorizedRanges;

  const StudentProfileState({
    required this.student,
    this.progress,
    this.quality,
    this.history = const [],
    this.notes = const [],
    this.attendance = const [],
    this.recitations = const [],
    this.memorizedRanges = const [],
  });

  StudentProfileState copyWith({
    StudentModel? student,
    StudentProgressModel? progress,
    StudentQualityModel? quality,
    List<StudentHistoryModel>? history,
    List<StudentNoteModel>? notes,
    List<AttendanceModel>? attendance,
    List<RecitationModel>? recitations,
    List<(int, int)>? memorizedRanges,
  }) {
    return StudentProfileState(
      student: student ?? this.student,
      progress: progress ?? this.progress,
      quality: quality ?? this.quality,
      history: history ?? this.history,
      notes: notes ?? this.notes,
      attendance: attendance ?? this.attendance,
      recitations: recitations ?? this.recitations,
      memorizedRanges: memorizedRanges ?? this.memorizedRanges,
    );
  }
}

final qualityWeeksFilterProvider = StateProvider.autoDispose<int>((ref) => 12);

class StudentProfileNotifier
    extends AutoDisposeFamilyAsyncNotifier<StudentProfileState, String> {
  @override
  Future<StudentProfileState> build(String arg) async {
    final repo = ref.watch(studentProfileRepositoryProvider);
    final weeks = ref.watch(qualityWeeksFilterProvider);
    final student = await repo.fetchStudentById(arg);
    if (student == null) {
      throw Exception('لم يتم العثور على الطالب');
    }

    final (
      progress,
      quality,
      history,
      notes,
      attendance,
      recitations,
      memorizedRanges,
    ) = await (
      repo.fetchStudentProgress(arg),
      repo.fetchStudentQuality(arg, weeks: weeks),
      repo.fetchStudentClassHistory(arg),
      repo.fetchStudentNotes(arg),
      repo.fetchStudentAttendance(arg),
      repo.fetchStudentRecitations(arg),
      repo.fetchStudentMemorizedRanges(arg),
    ).wait;

    return StudentProfileState(
      student: student,
      progress: progress,
      quality: quality,
      history: history,
      notes: notes,
      attendance: attendance,
      recitations: recitations,
      memorizedRanges: memorizedRanges,
    );
  }

  Future<void> addNote(String body) async {
    final repo = ref.read(studentProfileRepositoryProvider);
    final newNote = await repo.createStudentNote(arg, body);
    state = state.whenData((current) {
      return current.copyWith(notes: [newNote, ...current.notes]);
    });
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => build(arg));
  }
}

final studentProfileProvider =
    AutoDisposeAsyncNotifierProviderFamily<
      StudentProfileNotifier,
      StudentProfileState,
      String
    >(StudentProfileNotifier.new);
