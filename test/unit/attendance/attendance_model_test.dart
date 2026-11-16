import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/attendance/domain/models/attendance_model.dart';
import 'package:itqan/features/attendance/domain/models/attendance_status.dart';
import 'package:itqan/features/attendance/domain/models/attendance_summary.dart';

void main() {
  group('AttendanceStatus', () {
    test('fromString parses all enum values correctly', () {
      expect(AttendanceStatus.fromString('present'), AttendanceStatus.present);
      expect(AttendanceStatus.fromString('absent'), AttendanceStatus.absent);
      expect(AttendanceStatus.fromString('late'), AttendanceStatus.late);
      expect(AttendanceStatus.fromString('excused'), AttendanceStatus.excused);
      expect(AttendanceStatus.fromString('unknown'), AttendanceStatus.present);
      expect(AttendanceStatus.fromString(null), AttendanceStatus.present);
    });

    test('next cycles through states: present -> absent -> late -> excused -> present', () {
      expect(AttendanceStatus.present.next, AttendanceStatus.absent);
      expect(AttendanceStatus.absent.next, AttendanceStatus.late);
      expect(AttendanceStatus.late.next, AttendanceStatus.excused);
      expect(AttendanceStatus.excused.next, AttendanceStatus.present);
    });

    test('labelAr returns correct Arabic labels', () {
      expect(AttendanceStatus.present.labelAr, 'حاضر');
      expect(AttendanceStatus.absent.labelAr, 'غائب');
      expect(AttendanceStatus.late.labelAr, 'متأخر');
      expect(AttendanceStatus.excused.labelAr, 'بعذر');
    });
  });

  group('AttendanceModel', () {
    final testDate = DateTime(2026, 11, 10);

    test('fromMap parses map correctly with student join', () {
      final map = {
        'id': 'att-123',
        'student_id': 'stud-456',
        'class_id': 'cls-789',
        'session_date': '2026-11-10',
        'session': 1,
        'status': 'absent',
        'note': 'مريض',
        'recorded_by': 'teacher-001',
        'created_at': '2026-11-10T08:00:00Z',
        'students': {'full_name': 'محمد بن علي', 'student_no': 105},
      };

      final model = AttendanceModel.fromMap(map);

      expect(model.id, 'att-123');
      expect(model.studentId, 'stud-456');
      expect(model.classId, 'cls-789');
      expect(model.sessionDate.year, 2026);
      expect(model.sessionDate.month, 11);
      expect(model.sessionDate.day, 10);
      expect(model.session, 1);
      expect(model.status, AttendanceStatus.absent);
      expect(model.note, 'مريض');
      expect(model.recordedBy, 'teacher-001');
      expect(model.studentName, 'محمد بن علي');
      expect(model.studentNo, 105);
    });

    test('toMap serializes properly for Supabase upsert without class_id and recorded_by', () {
      final model = AttendanceModel(
        id: 'att-123',
        studentId: 'stud-456',
        classId: 'cls-789',
        sessionDate: testDate,
        status: AttendanceStatus.late,
        note: ' تأخر 10 دقائق ',
      );

      final map = model.toMap();

      expect(map['id'], 'att-123');
      expect(map['student_id'], 'stud-456');
      expect(map['session_date'], '2026-11-10');
      expect(map['session'], 1);
      expect(map['status'], 'late');
      expect(map['note'], 'تأخر 10 دقائق');
      // Server trigger trg_record_defaults sets class_id and recorded_by; client must NOT send them
      expect(map.containsKey('class_id'), isFalse);
      expect(map.containsKey('recorded_by'), isFalse);
    });

    test('copyWith updates specified fields only', () {
      final model = AttendanceModel(
        studentId: 's1',
        classId: 'c1',
        sessionDate: testDate,
      );

      final updated = model.copyWith(
        status: AttendanceStatus.excused,
        note: 'إجازة',
      );

      expect(updated.studentId, 's1');
      expect(updated.classId, 'c1');
      expect(updated.status, AttendanceStatus.excused);
      expect(updated.note, 'إجازة');
    });

    test('equality and hashCode match when fields are equal regardless of sessionDate time', () {
      final a1 = AttendanceModel(
        id: 'att-1',
        studentId: 's1',
        classId: 'c1',
        sessionDate: DateTime(2026, 11, 10, 8, 30),
        status: AttendanceStatus.late,
      );
      final a2 = AttendanceModel(
        id: 'att-1',
        studentId: 's1',
        classId: 'c1',
        sessionDate: DateTime(2026, 11, 10, 15, 45),
        status: AttendanceStatus.late,
      );

      expect(a1 == a2, isTrue);
      expect(a1.hashCode, equals(a2.hashCode));
    });
  });

  group('AttendanceSummary', () {
    test('fromStatuses aggregates counts accurately', () {
      final statuses = [
        AttendanceStatus.present,
        AttendanceStatus.present,
        AttendanceStatus.present,
        AttendanceStatus.absent,
        AttendanceStatus.late,
        AttendanceStatus.excused,
      ];

      final summary = AttendanceSummary.fromStatuses(statuses);

      expect(summary.total, 6);
      expect(summary.present, 3);
      expect(summary.absent, 1);
      expect(summary.late, 1);
      expect(summary.excused, 1);
      expect(summary.presentRate, closeTo(50.0, 0.01));
    });
  });
}
