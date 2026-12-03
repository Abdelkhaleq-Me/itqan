import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/utils/whatsapp_helper.dart';

void main() {
  group('WhatsAppHelper.normalizePhoneNumber', () {
    test('returns null for null, empty, or whitespace', () {
      expect(WhatsAppHelper.normalizePhoneNumber(null), isNull);
      expect(WhatsAppHelper.normalizePhoneNumber(''), isNull);
      expect(WhatsAppHelper.normalizePhoneNumber('   '), isNull);
      expect(WhatsAppHelper.normalizePhoneNumber('abc'), isNull);
    });

    test('converts local Algerian number starting with 0', () {
      expect(
        WhatsAppHelper.normalizePhoneNumber('0666123456'),
        equals('213666123456'),
      );
      expect(
        WhatsAppHelper.normalizePhoneNumber('05 55 12 34 56'),
        equals('213555123456'),
      );
      expect(
        WhatsAppHelper.normalizePhoneNumber('0770-11-22-33'),
        equals('213770112233'),
      );
    });

    test('handles + and 00 international prefixes', () {
      expect(
        WhatsAppHelper.normalizePhoneNumber('+213666123456'),
        equals('213666123456'),
      );
      expect(
        WhatsAppHelper.normalizePhoneNumber('00213666123456'),
        equals('213666123456'),
      );
      expect(
        WhatsAppHelper.normalizePhoneNumber('+212 612-345678'),
        equals('212612345678'),
      );
    });

    test('converts Arabic-Indic and Eastern Arabic-Indic digits', () {
      expect(
        WhatsAppHelper.normalizePhoneNumber('٠٦٦٦١٢٣٤٥٦'),
        equals('213666123456'),
      );
      expect(
        WhatsAppHelper.normalizePhoneNumber('+٢١٣٦٦٦١٢٣٤٥٦'),
        equals('213666123456'),
      );
    });

    test('rejects numbers that are too short or too long', () {
      expect(WhatsAppHelper.normalizePhoneNumber('06123'), isNull);
      expect(WhatsAppHelper.normalizePhoneNumber('1234567890123456'), isNull);
    });
  });

  group('WhatsAppHelper.buildAbsenceMessage', () {
    test('builds complete message with guardian, class, note, and school', () {
      final msg = WhatsAppHelper.buildAbsenceMessage(
        studentName: 'أحمد بن علي',
        guardianName: 'علي محمد',
        className: 'حلقة الفجر',
        sessionDate: DateTime(2026, 12, 2),
        session: 2,
        schoolName: 'مدرسة الإتقان',
        note: 'غياب بدون عذر مسبق',
      );

      expect(msg, contains('السلام عليكم علي محمد،'));
      expect(msg, contains('أحمد بن علي'));
      expect(msg, contains('حلقة الفجر'));
      expect(msg, contains('2026/12/02'));
      expect(msg, contains('(الحصة 2)'));
      expect(msg, contains('ملاحظة: غياب بدون عذر مسبق'));
      expect(msg, contains('— مدرسة الإتقان'));
    });

    test('builds fallback greeting when guardianName is missing', () {
      final msg = WhatsAppHelper.buildAbsenceMessage(
        studentName: 'يوسف',
        sessionDate: DateTime(2026, 12, 2),
      );

      expect(msg, contains('السلام عليكم ولي أمر الطالب (يوسف)،'));
      expect(msg, contains('بتاريخ 2026/12/02.'));
      expect(msg, isNot(contains('(الحصة')));
    });
  });

  group('WhatsAppHelper.buildWhatsAppUri', () {
    test('encodes wa.me URI with normalized phone and text query param', () {
      final uri = WhatsAppHelper.buildWhatsAppUri(
        normalizedPhone: '213666123456',
        message: 'السلام عليكم',
      );

      expect(uri.scheme, equals('https'));
      expect(uri.host, equals('wa.me'));
      expect(uri.path, equals('/213666123456'));
      expect(uri.queryParameters['text'], equals('السلام عليكم'));
    });
  });
}
