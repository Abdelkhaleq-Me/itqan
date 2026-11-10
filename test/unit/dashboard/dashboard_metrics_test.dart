import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/dashboard/domain/models/dashboard_metrics_model.dart';
import 'package:itqan/features/dashboard/domain/models/student_alert_model.dart';

void main() {
  group('DashboardMetricsModel JSON Parsing', () {
    final sampleMetricsJson = {
      'date': '2026-11-10',
      'week_start': '2026-11-08',
      'week_end': '2026-11-14',
      'total_active_students': 60,
      'present_today': 50,
      'absent_today': 6,
      'late_today': 4,
      'excused_today': 0,
      'recorded_today': 60,
      'attendance_rate': 90.0,
      'recited_today': 35,
      'total_recitations_today': 42,
      'week_avg_grade': 87.4,
      'classes': [
        {
          'class_id': '10000000-0000-0000-0000-000000000001',
          'class_name': 'حلقة الفرقان',
          'level_order': 1,
          'total_students': 20,
          'present_today': 18,
          'recorded_today': 20,
          'attendance_taken': true,
          'recited_today': 12,
        },
        {
          'class_id': '10000000-0000-0000-0000-000000000002',
          'class_name': 'حلقة النور',
          'level_order': 2,
          'total_students': 15,
          'present_today': 0,
          'recorded_today': 0,
          'attendance_taken': false,
          'recited_today': 0,
        },
      ],
      'classes_without_attendance': [
        {
          'class_id': '10000000-0000-0000-0000-000000000002',
          'class_name': 'حلقة النور',
        },
      ],
    };

    test('parses full dashboard metrics JSON correctly with attendance indicators and missing classes', () {
      final metrics = DashboardMetricsModel.fromJson(sampleMetricsJson);

      expect(metrics.date, DateTime(2026, 11, 10));
      expect(metrics.weekStart, DateTime(2026, 11, 8));
      expect(metrics.weekEnd, DateTime(2026, 11, 14));
      expect(metrics.totalActiveStudents, 60);
      expect(metrics.presentToday, 50);
      expect(metrics.absentToday, 6);
      expect(metrics.lateToday, 4);
      expect(metrics.recordedToday, 60);
      expect(metrics.attendanceRate, 90.0);
      expect(metrics.recitedToday, 35);
      expect(metrics.totalRecitationsToday, 42);
      expect(metrics.weekAvgGrade, 87.4);

      expect(metrics.classes.length, 2);
      final c1 = metrics.classes[0];
      expect(c1.classId, '10000000-0000-0000-0000-000000000001');
      expect(c1.className, 'حلقة الفرقان');
      expect(c1.levelOrder, 1);
      expect(c1.totalStudents, 20);
      expect(c1.presentToday, 18);
      expect(c1.recordedToday, 20);
      expect(c1.attendanceTaken, isTrue);
      expect(c1.recitedToday, 12);

      final c2 = metrics.classes[1];
      expect(c2.classId, '10000000-0000-0000-0000-000000000002');
      expect(c2.recordedToday, 0);
      expect(c2.attendanceTaken, isFalse);

      expect(metrics.classesWithoutAttendance.length, 1);
      final missing = metrics.classesWithoutAttendance.first;
      expect(missing.classId, '10000000-0000-0000-0000-000000000002');
      expect(missing.className, 'حلقة النور');
    });
  });

  group('StudentAlertModel JSON Parsing', () {
    test('parses alert models for all types correctly', () {
      final alert1 = StudentAlertModel.fromJson({
        'student_id': '20000000-0000-0000-0000-000000000001',
        'student_no': 101,
        'student_name': 'عمر بن الخطاب',
        'class_id': '10000000-0000-0000-0000-000000000001',
        'class_name': 'حلقة النور',
        'alert_type': 'consecutive_absence',
        'title': 'غياب متتابع',
        'message': 'غائب لمدة 3 حصص متتالية',
        'severity': 'danger',
        'metric_value': 3,
      });

      expect(alert1.alertType, 'consecutive_absence');
      expect(alert1.severity, 'danger');
      expect(alert1.metricValue, 3);
      expect(alert1.studentName, 'عمر بن الخطاب');

      final alert2 = StudentAlertModel.fromJson({
        'student_id': '20000000-0000-0000-0000-000000000002',
        'student_no': 102,
        'student_name': 'زيد بن ثابت',
        'class_id': '10000000-0000-0000-0000-000000000001',
        'class_name': 'حلقة النور',
        'alert_type': 'promotion_ready',
        'title': 'اقتراح ترقية',
        'message': 'أتم نطاق الحفظ المحدد',
        'severity': 'info',
      });

      expect(alert2.alertType, 'promotion_ready');
      expect(alert2.severity, 'info');
    });
  });
}
