import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';

class _FakeStudentsRepositoryForTransfer implements StudentsRepository {
  List<StudentModel> students = [];
  final List<({String studentId, String targetClassId})> moveCalls = [];
  final List<({List<String> studentIds, String targetClassId})> bulkMoveCalls =
      [];

  @override
  Future<List<StudentModel>> fetchStudents({
    String? classId,
    StudentStatus? status,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    return students.where((s) {
      if (classId != null && s.classId != classId) return false;
      if (status != null && s.status != status) return false;
      return true;
    }).toList();
  }

  @override
  Future<void> moveStudent({
    required String studentId,
    required String targetClassId,
  }) async {
    moveCalls.add((studentId: studentId, targetClassId: targetClassId));
    final idx = students.indexWhere((s) => s.id == studentId);
    if (idx != -1) {
      students[idx] = students[idx].copyWith(classId: targetClassId);
    }
  }

  @override
  Future<int> bulkMoveStudents({
    required List<String> studentIds,
    required String targetClassId,
  }) async {
    bulkMoveCalls.add((studentIds: studentIds, targetClassId: targetClassId));
    int movedCount = 0;
    for (final id in studentIds) {
      final idx = students.indexWhere((s) => s.id == id);
      if (idx != -1) {
        students[idx] = students[idx].copyWith(classId: targetClassId);
        movedCount++;
      }
    }
    return movedCount;
  }

  @override
  Future<StudentModel> createStudent(StudentModel student) async {
    students.add(student);
    return student;
  }

  @override
  Future<StudentModel> updateStudent(StudentModel student) async {
    final idx = students.indexWhere((s) => s.id == student.id);
    if (idx != -1) {
      students[idx] = student;
    }
    return student;
  }

  @override
  Future<void> updateStudentStatus(String id, StudentStatus newStatus) async {
    final idx = students.indexWhere((s) => s.id == id);
    if (idx != -1) {
      students[idx] = students[idx].copyWith(status: newStatus);
    }
  }

  @override
  Future<int> bulkImportStudents(
    List<Map<String, dynamic>> studentsData,
  ) async => 0;

  @override
  Future<List<StudentModel>> fetchPendingStudents() async => [];

  @override
  Future<void> approveStudentRegistration({
    required String studentId,
    required String action,
  }) async {}
}

void main() {
  group('Student Class Transfer History Tests', () {
    late _FakeStudentsRepositoryForTransfer fakeRepo;
    late ProviderContainer container;

    const studentA = StudentModel(
      id: 'student_a',
      studentNo: 101,
      fullName: 'حمزة بن عبد المطلب',
      classId: 'class_1',
      className: 'حلقة الفرقان',
    );

    const studentB = StudentModel(
      id: 'student_b',
      studentNo: 102,
      fullName: 'جعفر بن أبي طالب',
      classId: 'class_1',
      className: 'حلقة الفرقان',
    );

    const studentC = StudentModel(
      id: 'student_c',
      studentNo: 103,
      fullName: 'زيد بن حارثة',
      classId: 'class_2',
      className: 'حلقة النور',
    );

    setUp(() {
      fakeRepo = _FakeStudentsRepositoryForTransfer()
        ..students = [studentA, studentB, studentC];

      container = ProviderContainer(
        overrides: [studentsRepositoryProvider.overrideWithValue(fakeRepo)],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('moving single student updates student classId and triggers repository moveStudent', () async {
      final notifier = container.read(studentsNotifierProvider.notifier);
      await container.read(studentsNotifierProvider.future);

      await notifier.moveStudent(
        studentId: 'student_a',
        targetClassId: 'class_2',
      );

      expect(fakeRepo.moveCalls.length, 1);
      expect(fakeRepo.moveCalls.first.studentId, 'student_a');
      expect(fakeRepo.moveCalls.first.targetClassId, 'class_2');

      final updatedList = await container.read(studentsNotifierProvider.future);
      final movedStudent = updatedList.firstWhere((s) => s.id == 'student_a');
      expect(movedStudent.classId, 'class_2');
    });

    test('bulkMoveStudents updates all selected students and resets selectedStudentIdsProvider', () async {
      final notifier = container.read(studentsNotifierProvider.notifier);
      await container.read(studentsNotifierProvider.future);

      // Select student A and student B
      notifier.toggleSelectStudent('student_a');
      notifier.toggleSelectStudent('student_b');

      expect(container.read(selectedStudentIdsProvider), {
        'student_a',
        'student_b',
      });

      // Perform bulk move to class 3
      final movedCount = await notifier.bulkMoveStudents(
        studentIds: ['student_a', 'student_b'],
        targetClassId: 'class_3',
      );

      expect(movedCount, 2);
      expect(fakeRepo.bulkMoveCalls.length, 1);
      expect(fakeRepo.bulkMoveCalls.first.targetClassId, 'class_3');

      // Selection should be cleared after move
      expect(container.read(selectedStudentIdsProvider), isEmpty);

      final updatedList = await container.read(studentsNotifierProvider.future);
      expect(
        updatedList.firstWhere((s) => s.id == 'student_a').classId,
        'class_3',
      );
      expect(
        updatedList.firstWhere((s) => s.id == 'student_b').classId,
        'class_3',
      );
      // Student C remains in class 2
      expect(
        updatedList.firstWhere((s) => s.id == 'student_c').classId,
        'class_2',
      );
    });

    test('selectAllStudents and clearSelection manage selection correctly', () {
      final notifier = container.read(studentsNotifierProvider.notifier);

      notifier.selectAllStudents([studentA, studentB, studentC]);
      expect(container.read(selectedStudentIdsProvider), {
        'student_a',
        'student_b',
        'student_c',
      });

      notifier.clearSelection();
      expect(container.read(selectedStudentIdsProvider), isEmpty);
    });
  });
}
