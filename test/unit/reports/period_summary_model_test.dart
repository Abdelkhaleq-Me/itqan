import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/reports/domain/models/period_summary_model.dart';

void main() {
  group('PeriodSummaryModel JSON Parsing', () {
    final sampleJson = {
      'from_date': '2026-11-01',
      'to_date': '2026-11-07',
      'class_id': '10000000-0000-0000-0000-000000000001',
      'attendance': {
        'total_sessions': 50,
        'recorded_sessions': 50,
        'present_count': 45,
        'absent_count': 3,
        'late_count': 2,
        'excused_count': 0,
        'attendance_rate': 94.0,
      },
      'recitations': {
        'total_count': 25,
        'new_count': 15,
        'near_review_count': 7,
        'far_review_count': 3,
        'new_ayahs_count': 120,
        'avg_grade_score': 88.5,
        'total_mistakes': 12,
        'total_hesitations': 18,
      },
      'students': [
        {
          'student_id': '20000000-0000-0000-0000-000000000001',
          'student_no': 101,
          'full_name': 'محمد عبد الله',
          'class_name': 'حلقة الفرقان',
          'total_attendance': 5,
          'present_attendance': 5,
          'absent_attendance': 0,
          'late_attendance': 1,
          'excused_attendance': 0,
          'attendance_rate': 100.0,
          'recitations_count': 4,
          'new_ayahs': 30,
          'avg_score': 92.5,
          'mistakes': 1,
          'hesitations': 2,
        },
      ],
    };

    test('parses full period summary JSON correctly with recorded_sessions and detailed attendance breakdown', () {
      final model = PeriodSummaryModel.fromJson(sampleJson);

      expect(model.fromDate, DateTime(2026, 11));
      expect(model.toDate, DateTime(2026, 11, 7));
      expect(model.classId, '10000000-0000-0000-0000-000000000001');

      // Attendance
      expect(model.attendance.totalSessions, 50);
      expect(model.attendance.recordedSessions, 50);
      expect(model.attendance.presentCount, 45);
      expect(model.attendance.absentCount, 3);
      expect(model.attendance.lateCount, 2);
      expect(model.attendance.excusedCount, 0);
      expect(model.attendance.attendanceRate, 94.0);

      // Recitations
      expect(model.recitations.totalCount, 25);
      expect(model.recitations.newCount, 15);
      expect(model.recitations.nearReviewCount, 7);
      expect(model.recitations.farReviewCount, 3);
      expect(model.recitations.newAyahsCount, 120);
      expect(model.recitations.avgGradeScore, 88.5);
      expect(model.recitations.totalMistakes, 12);
      expect(model.recitations.totalHesitations, 18);

      // Students
      expect(model.students.length, 1);
      final st = model.students.first;
      expect(st.studentNo, 101);
      expect(st.fullName, 'محمد عبد الله');
      expect(st.className, 'حلقة الفرقان');
      expect(st.totalAttendance, 5);
      expect(st.presentAttendance, 5);
      expect(st.absentAttendance, 0);
      expect(st.lateAttendance, 1);
      expect(st.excusedAttendance, 0);
      expect(st.attendanceRate, 100.0);
      expect(st.recitationsCount, 4);
      expect(st.newAyahs, 30);
      expect(st.avgScore, 92.5);
    });

    test('handles empty or missing nested fields with safe defaults', () {
      final model = PeriodSummaryModel.fromJson({});

      expect(model.attendance.totalSessions, 0);
      expect(model.attendance.recordedSessions, 0);
      expect(model.attendance.attendanceRate, 0.0);
      expect(model.recitations.totalCount, 0);
      expect(model.recitations.avgGradeScore, 0.0);
      expect(model.students, isEmpty);
    });

    test('supports alternative recitation keys new_ayahs and avg_score', () {
      final json = {
        'recitations': {
          'total_count': 10,
          'new_count': 5,
          'new_ayahs': 42,
          'avg_score': 85.0,
        },
      };

      final model = PeriodSummaryModel.fromJson(json);
      expect(model.recitations.newAyahsCount, 42);
      expect(model.recitations.avgGradeScore, 85.0);
    });
  });
}
