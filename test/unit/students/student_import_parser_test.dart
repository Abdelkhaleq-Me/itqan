import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/features/students/domain/services/student_import_parser.dart';

void main() {
  group('StudentImportParser', () {
    final classMap = {
      'حلقة الإمام نافع': 'class-uuid-1',
      'حلقة قالون': 'class-uuid-2',
    };

    test('parses CSV with Arabic headers and various valid rows', () {
      const csv = '''
الاسم الكامل,تاريخ الميلاد,اسم الولي,هاتف الولي,الطبقة
عبد الرحمن محمد,2015-05-10,محمد علي,0555112233,حلقة الإمام نافع
ياسين إبراهيم,15/08/2014,إبراهيم خليل,0666223344,
''';

      final rows = StudentImportParser.parseCsvString(csv, classMap);

      expect(rows.length, 2);

      // Row 1: has class
      final r1 = rows[0];
      expect(r1.rowNumber, 2);
      expect(r1.fullName, 'عبد الرحمن محمد');
      expect(r1.parsedBirthDate, DateTime(2015, 5, 10));
      expect(r1.guardianName, 'محمد علي');
      expect(r1.guardianPhone, '0555112233');
      expect(r1.className, 'حلقة الإمام نافع');
      expect(r1.resolvedClassId, 'class-uuid-1');
      expect(r1.isValid, true);
      expect(r1.errors, isEmpty);

      // Row 2: unassigned class (allowed)
      final r2 = rows[1];
      expect(r2.rowNumber, 3);
      expect(r2.fullName, 'ياسين إبراهيم');
      expect(r2.parsedBirthDate, DateTime(2014, 8, 15));
      expect(r2.className, isNull);
      expect(r2.resolvedClassId, isNull);
      expect(r2.isValid, true);
      expect(r2.errors, isEmpty);
    });

    test('parses CSV with English headers and catches validation errors', () {
      const csv = '''
full_name,birth_date,guardian_name,guardian_phone,class_name
,2015-01-01,ولي أمر,0555000000,حلقة قالون
عمر بن الخطاب,not-a-date,الولي,0555000000,حلقة قالون
عثمان بن عفان,2013-10-10,الولي,0555000000,طبقة غير موجودة
''';

      final rows = StudentImportParser.parseCsvString(csv, classMap);

      expect(rows.length, 3);

      // Row 1: missing name
      expect(rows[0].fullName, '');
      expect(rows[0].isValid, false);
      expect(rows[0].errors, contains('الاسم الكامل مطلوب'));

      // Row 2: invalid date
      expect(rows[1].fullName, 'عمر بن الخطاب');
      expect(rows[1].isValid, false);
      expect(rows[1].errors.first, contains('صيغة تاريخ الميلاد غير صالحة'));

      // Row 3: non-existent class
      expect(rows[2].fullName, 'عثمان بن عفان');
      expect(rows[2].isValid, false);
      expect(rows[2].errors.first, contains('الطبقة غير موجودة'));
    });

    test('supports semicolon delimited CSV', () {
      const csv =
          'full_name;birth_date;guardian_name;guardian_phone;class_name\n'
          'حمزة بن عبد المطلب;2012-04-01;عبد المطلب;0555999888;حلقة قالون';

      final rows = StudentImportParser.parseCsvString(csv, classMap);

      expect(rows.length, 1);
      expect(rows[0].fullName, 'حمزة بن عبد المطلب');
      expect(rows[0].resolvedClassId, 'class-uuid-2');
      expect(rows[0].isValid, true);
    });

    test('normalizes Arabic characters when matching class names', () {
      const csv = '''
full_name,birth_date,guardian_name,guardian_phone,class_name
علي بن أبي طالب,2015-01-01,أبو طالب,0555000000,حلقة الامام نافع
''';

      final rows = StudentImportParser.parseCsvString(csv, classMap);

      expect(rows.length, 1);
      expect(rows[0].resolvedClassId, 'class-uuid-1');
      expect(rows[0].isValid, true);
    });

    test('converts valid rows to database insert map', () {
      const csv = '''
full_name,birth_date,guardian_name,guardian_phone,class_name
مصعب بن عمير,2014-03-25,عمير,0777112233,حلقة قالون
''';

      final rows = StudentImportParser.parseCsvString(csv, classMap);
      final dbMap = rows[0].toDatabaseMap();

      expect(dbMap['full_name'], 'مصعب بن عمير');
      expect(dbMap['birth_date'], '2014-03-25');
      expect(dbMap['guardian_name'], 'عمير');
      expect(dbMap['guardian_phone'], '0777112233');
      expect(dbMap['class_id'], 'class-uuid-2');
      expect(dbMap['status'], 'active');
    });

    test('does not confuse guardian name or student id headers with student full name', () {
      const csv = '''
رقم الطالب,اسم الطالب,حالة الطالب,اسم ولي الأمر,هاتف ولي الأمر
101,سعد بن معاذ,نشط,معاذ بن النعمان,0555443322
''';

      final rows = StudentImportParser.parseCsvString(csv, classMap);

      expect(rows.length, 1);
      expect(rows[0].fullName, 'سعد بن معاذ');
      expect(rows[0].guardianName, 'معاذ بن النعمان');
      expect(rows[0].guardianPhone, '0555443322');
      expect(rows[0].isValid, true);
    });
  });
}
