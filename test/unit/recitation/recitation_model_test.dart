import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/recitation/domain/models/grade_scale.dart';
import 'package:itqan/features/recitation/domain/models/recitation_kind.dart';
import 'package:itqan/features/recitation/domain/models/recitation_model.dart';

void main() {
  group('RecitationKind', () {
    test('fromString parses kind codes correctly', () {
      expect(RecitationKind.fromString('new'), RecitationKind.newRecitation);
      expect(
        RecitationKind.fromString('near_review'),
        RecitationKind.nearReview,
      );
      expect(RecitationKind.fromString('far_review'), RecitationKind.farReview);
      expect(
        RecitationKind.fromString('unknown'),
        RecitationKind.newRecitation,
      );
      expect(RecitationKind.fromString(null), RecitationKind.newRecitation);
    });

    test('labelAr returns proper Arabic titles', () {
      expect(RecitationKind.newRecitation.labelAr, 'حفظ جديد');
      expect(RecitationKind.nearReview.labelAr, 'مراجعة قريبة');
      expect(RecitationKind.farReview.labelAr, 'مراجعة بعيدة');
    });
  });

  group('GradeScale', () {
    test('matches SPEC scores and passing criteria', () {
      expect(GradeScale.excellent.score, 95);
      expect(GradeScale.excellent.isPassing, isTrue);

      expect(GradeScale.veryGood.score, 85);
      expect(GradeScale.veryGood.isPassing, isTrue);

      expect(GradeScale.good.score, 75);
      expect(GradeScale.good.isPassing, isTrue);

      expect(GradeScale.acceptable.score, 60);
      expect(GradeScale.acceptable.isPassing, isTrue);

      expect(GradeScale.weak.score, 40);
      expect(GradeScale.weak.isPassing, isFalse);
    });

    test('fromString parses all grade codes correctly', () {
      expect(GradeScale.fromString('excellent'), GradeScale.excellent);
      expect(GradeScale.fromString('very_good'), GradeScale.veryGood);
      expect(GradeScale.fromString('good'), GradeScale.good);
      expect(GradeScale.fromString('acceptable'), GradeScale.acceptable);
      expect(GradeScale.fromString('weak'), GradeScale.weak);
      expect(GradeScale.fromString(null), GradeScale.excellent);
    });
  });

  group('RecitationModel', () {
    final testDate = DateTime(2026, 11, 10);

    test('fromMap parses map correctly with student join', () {
      final map = {
        'id': 'rec-123',
        'student_id': 'stud-001',
        'class_id': 'cls-001',
        'session_date': '2026-11-10',
        'session': 1,
        'kind': 'new',
        'from_ayah_id': 8,
        'to_ayah_id': 25,
        'grade_code': 'excellent',
        'mistakes': 1,
        'hesitations': 2,
        'note': 'ممتاز مع تكرار آية 15',
        'recorded_by': 'teacher-1',
        'created_at': '2026-11-10T10:00:00Z',
        'students': {'full_name': 'عمر بن الخطاب'},
      };

      final model = RecitationModel.fromMap(map);

      expect(model.id, 'rec-123');
      expect(model.studentId, 'stud-001');
      expect(model.classId, 'cls-001');
      expect(model.sessionDate.year, 2026);
      expect(model.sessionDate.month, 11);
      expect(model.sessionDate.day, 10);
      expect(model.kind, RecitationKind.newRecitation);
      expect(model.fromAyahId, 8);
      expect(model.toAyahId, 25);
      expect(model.grade, GradeScale.excellent);
      expect(model.mistakes, 1);
      expect(model.hesitations, 2);
      expect(model.note, 'ممتاز مع تكرار آية 15');
      expect(model.studentName, 'عمر بن الخطاب');
    });

    test('toMap serializes properly for Supabase insertion without class_id and recorded_by', () {
      final model = RecitationModel(
        id: 'rec-123',
        studentId: 'stud-001',
        classId: 'cls-001',
        sessionDate: testDate,
        kind: RecitationKind.nearReview,
        fromAyahId: 10,
        toAyahId: 30,
        grade: GradeScale.good,
        mistakes: 2,
        note: ' يحتاج مراجعة ',
      );

      final map = model.toMap();

      expect(map['id'], 'rec-123');
      expect(map['student_id'], 'stud-001');
      expect(map['session_date'], '2026-11-10');
      expect(map['kind'], 'near_review');
      expect(map['from_ayah_id'], 10);
      expect(map['to_ayah_id'], 30);
      expect(map['grade_code'], 'good');
      expect(map['mistakes'], 2);
      expect(map['hesitations'], 0);
      expect(map['note'], 'يحتاج مراجعة');
      // Server sets class_id and recorded_by
      expect(map.containsKey('class_id'), isFalse);
      expect(map.containsKey('recorded_by'), isFalse);
    });

    test('copyWith updates specified fields only', () {
      final model = RecitationModel(
        studentId: 's1',
        classId: 'c1',
        sessionDate: testDate,
        fromAyahId: 1,
        toAyahId: 7,
      );

      final updated = model.copyWith(grade: GradeScale.veryGood, mistakes: 3);

      expect(updated.studentId, 's1');
      expect(updated.fromAyahId, 1);
      expect(updated.toAyahId, 7);
      expect(updated.grade, GradeScale.veryGood);
      expect(updated.mistakes, 3);
    });

    test('enforces toAyahId >= fromAyahId in constructor assertion', () {
      expect(
        () => RecitationModel(
          studentId: 's1',
          classId: 'c1',
          sessionDate: testDate,
          fromAyahId: 20,
          toAyahId: 10,
        ),
        throwsAssertionError,
      );
    });

    test('equality and hashCode match when fields are equal regardless of sessionDate time', () {
      final r1 = RecitationModel(
        id: 'rec-1',
        studentId: 's1',
        classId: 'c1',
        sessionDate: DateTime(2026, 11, 10, 9, 30),
        fromAyahId: 10,
        toAyahId: 20,
      );
      final r2 = RecitationModel(
        id: 'rec-1',
        studentId: 's1',
        classId: 'c1',
        sessionDate: DateTime(2026, 11, 10, 14, 15),
        fromAyahId: 10,
        toAyahId: 20,
      );

      expect(r1 == r2, isTrue);
      expect(r1.hashCode, equals(r2.hashCode));
    });
  });
}
