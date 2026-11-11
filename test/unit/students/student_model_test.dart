import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/students/domain/models/student_model.dart';
import 'package:itqan/features/students/domain/models/student_status.dart';

void main() {
  group('StudentStatus', () {
    test('parses correctly from strings', () {
      expect(StudentStatus.fromString('active'), StudentStatus.active);
      expect(
        StudentStatus.fromString('pending_approval'),
        StudentStatus.pendingApproval,
      );
      expect(StudentStatus.fromString('paused'), StudentStatus.paused);
      expect(StudentStatus.fromString('graduated'), StudentStatus.graduated);
      expect(StudentStatus.fromString('left'), StudentStatus.left);
      expect(StudentStatus.fromString('UNKNOWN'), StudentStatus.active);
      expect(StudentStatus.fromString(null), StudentStatus.active);
    });
  });

  group('StudentModel', () {
    test('parses from valid JSON with joined classes', () {
      final json = {
        'id': 'std-1',
        'student_no': 105,
        'full_name': 'محمد الأمين',
        'birth_date': '2015-06-15',
        'guardian_name': 'الأب عبد القادر',
        'guardian_phone': '0550123456',
        'class_id': 'cls-1',
        'status': 'active',
        'enrolled_on': '2026-09-01',
        'notes': 'طالب مجتهد',
        'created_at': '2026-11-10T00:00:00.000Z',
        'classes': {'id': 'cls-1', 'name': 'حلقة ورش'},
      };

      final model = StudentModel.fromJson(json);

      expect(model.id, 'std-1');
      expect(model.studentNo, 105);
      expect(model.fullName, 'محمد الأمين');
      expect(model.birthDate, DateTime(2015, 6, 15));
      expect(model.guardianName, 'الأب عبد القادر');
      expect(model.guardianPhone, '0550123456');
      expect(model.classId, 'cls-1');
      expect(model.className, 'حلقة ورش');
      expect(model.status, StudentStatus.active);
      expect(model.notes, 'طالب مجتهد');
    });

    test('handles default fallbacks for unassigned students', () {
      final json = {
        'id': 'std-2',
        'student_no': 106,
        'full_name': 'إبراهيم خليل',
      };

      final model = StudentModel.fromJson(json);

      expect(model.id, 'std-2');
      expect(model.studentNo, 106);
      expect(model.fullName, 'إبراهيم خليل');
      expect(model.classId, isNull);
      expect(model.className, isNull);
      expect(model.birthDate, isNull);
      expect(model.status, StudentStatus.active);
    });

    test('toMap converts fields appropriately for database operations', () {
      final model = StudentModel(
        id: 'std-3',
        fullName: 'يوسف الصديق',
        birthDate: DateTime(2014, 5, 20),
        guardianName: 'عمر',
        guardianPhone: '0661000000',
        classId: 'cls-2',
        status: StudentStatus.paused,
        notes: 'في إجازة',
      );

      final map = model.toMap();

      expect(map['full_name'], 'يوسف الصديق');
      expect(map['birth_date'], '2014-05-20');
      expect(map['guardian_name'], 'عمر');
      expect(map['guardian_phone'], '0661000000');
      expect(map['class_id'], 'cls-2');
      expect(map['status'], 'paused');
      expect(map['notes'], 'في إجازة');
      expect(map.containsKey('id'), false);
    });

    test('copyWith updates specified fields only', () {
      const model = StudentModel(
        id: 'std-4',
        fullName: 'صالح',
        classId: 'cls-1',
        status: StudentStatus.active,
      );

      final moved = model.copyWith(
        classId: 'cls-99',
        className: 'حلقة قالون',
        status: StudentStatus.graduated,
      );

      expect(moved.id, 'std-4');
      expect(moved.fullName, 'صالح');
      expect(moved.classId, 'cls-99');
      expect(moved.className, 'حلقة قالون');
      expect(moved.status, StudentStatus.graduated);
    });
  });
}
