import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/reports/domain/models/attendance_matrix_model.dart';

void main() {
  group('AttendanceMatrixModel JSON Parsing', () {
    final sampleJson = {
      'class_id': '10000000-0000-0000-0000-000000000001',
      'class_name': 'حلقة الفرقان',
      'from_date': '2026-11-08',
      'to_date': '2026-11-10',
      'dates': ['2026-11-08', '2026-11-09', '2026-11-10'],
      'students': [
        {
          'student_id': '20000000-0000-0000-0000-000000000001',
          'student_no': 101,
          'full_name': 'أحمد إبراهيم',
          'records': {
            '2026-11-08': 'present',
            '2026-11-09': 'present',
            '2026-11-10': 'late',
          },
          'present_count': 2,
          'absent_count': 0,
          'late_count': 1,
          'excused_count': 0,
          'total_recorded': 3,
          'attendance_rate': 100.0,
        },
        {
          'student_id': '20000000-0000-0000-0000-000000000002',
          'student_no': 102,
          'full_name': 'عمر يوسف',
          'records': {
            '2026-11-08': 'absent',
            '2026-11-09': 'absent',
            '2026-11-10': 'absent',
          },
          'present_count': 0,
          'absent_count': 3,
          'late_count': 0,
          'excused_count': 0,
          'total_recorded': 3,
          'attendance_rate': 0.0,
        },
      ],
    };

    test('parses full matrix JSON accurately', () {
      final matrix = AttendanceMatrixModel.fromJson(sampleJson);

      expect(matrix.classId, '10000000-0000-0000-0000-000000000001');
      expect(matrix.className, 'حلقة الفرقان');
      expect(matrix.dates.length, 3);
      expect(matrix.dates.first, DateTime(2026, 11, 8));
      expect(matrix.dates.last, DateTime(2026, 11, 10));

      expect(matrix.students.length, 2);

      final s1 = matrix.students[0];
      expect(s1.studentNo, 101);
      expect(s1.fullName, 'أحمد إبراهيم');
      expect(s1.records['2026-11-08'], 'present');
      expect(s1.records['2026-11-10'], 'late');
      expect(s1.presentCount, 2);
      expect(s1.lateCount, 1);
      expect(s1.attendanceRate, 100.0);

      final s2 = matrix.students[1];
      expect(s2.studentNo, 102);
      expect(s2.absentCount, 3);
      expect(s2.attendanceRate, 0.0);
    });

    test('handles empty dates and students safely', () {
      final emptyMatrix = AttendanceMatrixModel.fromJson({});
      expect(emptyMatrix.classId, '');
      expect(emptyMatrix.dates, isEmpty);
      expect(emptyMatrix.students, isEmpty);
    });
  });
}
