import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/features/attendance/data/attendance_repository.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/attendance/domain/models/attendance_status.dart';
import 'package:itqan/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:itqan/features/auth/data/auth_repository.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;

class FakeAuthRepository implements AuthRepository {
  @override
  Future<UserProfile?> getCurrentUserProfile() async => null;

  @override
  Stream<supa.AuthState> get onAuthStateChange => const Stream.empty();

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
    UserRole? expectedRole,
  }) => throw UnimplementedError();

  @override
  Future<UserProfile> changePassword({required String newPassword}) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

class FakeAttendanceRepository implements AttendanceRepository {
  bool shouldThrow = false;
  Exception exceptionToThrow = const ServerTimeoutException();

  @override
  Future<void> batchUpsertAttendance(List<AttendanceModel> records) async {
    if (shouldThrow) {
      throw exceptionToThrow;
    }
  }

  @override
  Future<void> deleteAttendance(String id) async {
    if (shouldThrow) {
      throw exceptionToThrow;
    }
  }

  @override
  Future<List<AttendanceModel>> fetchClassAttendance({
    required String classId,
    required DateTime date,
    int session = 1,
  }) async {
    return [];
  }

  @override
  Future<int> fetchEditWindowDays() async {
    return 3;
  }
}

class FakeStudentsRepository implements StudentsRepository {
  List<StudentModel> mockStudents = [];

  @override
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    StudentStatus? status,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    return mockStudents;
  }

  @override
  Future<StudentModel> createStudent(StudentModel student) async => student;

  @override
  Future<StudentModel> updateStudent(StudentModel student) async => student;

  @override
  Future<void> updateStudentStatus(String id, StudentStatus newStatus) async {}

  @override
  Future<void> moveStudent({
    required String studentId,
    required String targetClassId,
  }) async {}

  @override
  Future<int> bulkMoveStudents({
    required List<String> studentIds,
    required String targetClassId,
  }) async => studentIds.length;

  @override
  Future<int> bulkImportStudents(
    List<Map<String, dynamic>> studentsData,
  ) async => studentsData.length;

  @override
  Future<List<StudentModel>> fetchPendingStudents() async => [];

  @override
  Future<void> approveStudentRegistration({
    required String studentId,
    required String action,
  }) async {}
}

final _refProvider = Provider<Ref>((ref) => ref);

void main() {
  group('Form State & Unsubmitted Data Protection', () {
    late ProviderContainer container;
    late FakeAttendanceRepository attendanceRepo;
    late FakeStudentsRepository studentsRepo;
    late AttendanceNotifier notifier;

    final testStudent = StudentModel(
      id: 'student-123',
      classId: 'class-1',
      fullName: 'عبد الرحمن بن مسعود',
      birthDate: DateTime(2014, 5),
      createdAt: DateTime.now(),
    );

    setUp(() {
      attendanceRepo = FakeAttendanceRepository();
      studentsRepo = FakeStudentsRepository()..mockStudents = [testStudent];
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );

      notifier = AttendanceNotifier(
        attendanceRepo,
        studentsRepo,
        container.read(_refProvider),
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('AttendanceNotifier preserves user inputs and statuses when network fails during save', () async {
      // 1. Initialize attendance for class
      await notifier.initialize(classId: 'class-1');
      expect(notifier.state.students.length, equals(1));
      expect(
        notifier.state.statuses['student-123'],
        equals(AttendanceStatus.present),
      );

      // 2. Teacher modifies status to late and enters a custom note
      notifier.setStatus('student-123', AttendanceStatus.late);
      notifier.setNote('student-123', 'تأخر 20 دقيقة بعذر مقبول');

      expect(
        notifier.state.statuses['student-123'],
        equals(AttendanceStatus.late),
      );
      expect(
        notifier.state.notes['student-123'],
        equals('تأخر 20 دقيقة بعذر مقبول'),
      );
      expect(notifier.state.isModified, isTrue);

      // 3. Simulate spotty mosque network: server timeout during submission
      attendanceRepo.shouldThrow = true;
      attendanceRepo.exceptionToThrow = const ServerTimeoutException();

      final result = await notifier.saveAttendance();

      // 4. Assert save failed gracefully
      expect(result, isFalse);
      expect(notifier.state.isSaving, isFalse);
      expect(
        notifier.state.errorMessage,
        equals(
          'استغرق الخادم وقتاً أطول من المعتاد للاستجابة، جارٍ إعادة المحاولة...',
        ),
      );

      // 5. CRITICAL: Form state MUST remain intact!
      expect(
        notifier.state.statuses['student-123'],
        equals(AttendanceStatus.late),
        reason: 'Student status must not reset to default on network error',
      );
      expect(
        notifier.state.notes['student-123'],
        equals('تأخر 20 دقيقة بعذر مقبول'),
        reason: 'Teacher entered note must not be discarded on timeout',
      );
      expect(notifier.state.students.length, equals(1));

      // 6. Simulate second failure: No internet connection
      attendanceRepo.exceptionToThrow = const NoInternetException();
      final secondResult = await notifier.saveAttendance();

      expect(secondResult, isFalse);
      expect(
        notifier.state.errorMessage,
        equals('لا يوجد اتصال بالإنترنت، يُرجى التحقق من الشبكة'),
      );
      expect(
        notifier.state.statuses['student-123'],
        equals(AttendanceStatus.late),
      );
      expect(
        notifier.state.notes['student-123'],
        equals('تأخر 20 دقيقة بعذر مقبول'),
      );

      // 7. Network recovers: save succeeds
      attendanceRepo.shouldThrow = false;
      final recoveredResult = await notifier.saveAttendance();
      expect(recoveredResult, isTrue);
      expect(notifier.state.isSaving, isFalse);
      expect(notifier.state.errorMessage, isNull);
    });
  });
}
