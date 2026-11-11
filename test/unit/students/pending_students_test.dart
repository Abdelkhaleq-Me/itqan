import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';

class MockStudentsRepository implements StudentsRepository {
  List<StudentModel> students = [];
  String? lastApprovedId;
  String? lastAction;

  @override
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    StudentStatus? status,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    return students;
  }

  @override
  Future<List<StudentModel>> fetchPendingStudents() async {
    return students
        .where((s) => s.status == StudentStatus.pendingApproval)
        .toList();
  }

  @override
  Future<void> approveStudentRegistration({
    required String studentId,
    required String action,
  }) async {
    lastApprovedId = studentId;
    lastAction = action;

    final index = students.indexWhere((s) => s.id == studentId);
    if (index != -1) {
      if (action == 'approve') {
        students[index] = students[index].copyWith(
          status: StudentStatus.active,
        );
      } else if (action == 'reject') {
        students[index] = students[index].copyWith(status: StudentStatus.left);
      }
    }
  }

  @override
  Future<StudentModel> createStudent(StudentModel student) async {
    final created = student.copyWith(id: 'std-${students.length + 1}');
    students.add(created);
    return created;
  }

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
}

void main() {
  group('Pending Students & Approval Flow', () {
    late MockStudentsRepository repo;
    late ProviderContainer container;

    setUp(() {
      repo = MockStudentsRepository();
      repo.students = [
        const StudentModel(
          id: 'std-1',
          fullName: 'طالب معلق 1',
          classId: 'cls-1',
          status: StudentStatus.pendingApproval,
        ),
        const StudentModel(
          id: 'std-2',
          fullName: 'طالب نشط',
          classId: 'cls-1',
          status: StudentStatus.active,
        ),
      ];

      container = ProviderContainer(
        overrides: [studentsRepositoryProvider.overrideWithValue(repo)],
      );
    });

    tearDown(() => container.dispose());

    test(
      'fetchPendingStudents filters only pending approval students',
      () async {
        final pending = await repo.fetchPendingStudents();
        expect(pending.length, 1);
        expect(pending.first.id, 'std-1');
        expect(pending.first.status, StudentStatus.pendingApproval);
      },
    );

    test(
      'approveStudentRegistration with approve sets status to active',
      () async {
        final notifier = container.read(pendingStudentsProvider.notifier);
        await notifier.approveStudent('std-1');

        expect(repo.lastApprovedId, 'std-1');
        expect(repo.lastAction, 'approve');

        final pendingAfter = await repo.fetchPendingStudents();
        expect(pendingAfter.isEmpty, true);
      },
    );

    test(
      'approveStudentRegistration with reject sets status to left',
      () async {
        final notifier = container.read(pendingStudentsProvider.notifier);
        await notifier.rejectStudent('std-1');

        expect(repo.lastApprovedId, 'std-1');
        expect(repo.lastAction, 'reject');

        final pendingAfter = await repo.fetchPendingStudents();
        expect(pendingAfter.isEmpty, true);
      },
    );
  });
}
