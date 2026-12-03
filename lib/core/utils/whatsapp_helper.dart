import 'package:url_launcher/url_launcher.dart';

/// Pure helpers and launcher for sending WhatsApp messages via `wa.me`.
class WhatsAppHelper {
  WhatsAppHelper._();

  /// Default country calling code (Algeria) when a local number starts with `0`.
  static const String defaultCountryCode = '213';

  static const int _minE164Digits = 9;
  static const int _maxE164Digits = 15;

  /// Normalizes a phone number into E.164 digits without `+` or `00` prefix.
  ///
  /// Returns `null` if [rawPhone] is null, empty, or does not contain a valid
  /// digit count (9..15 digits after normalization).
  static String? normalizePhoneNumber(
    String? rawPhone, {
    String defaultCountryCode = WhatsAppHelper.defaultCountryCode,
  }) {
    if (rawPhone == null) return null;

    final ascii = _toAsciiDigits(rawPhone);
    var digits = ascii.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;

    if (digits.startsWith('00')) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0')) {
      final cleanCountry = _toAsciiDigits(defaultCountryCode)
          .replaceAll(RegExp(r'\D'), '');
      digits = '$cleanCountry${digits.substring(1)}';
    }

    if (digits.length < _minE164Digits || digits.length > _maxE164Digits) {
      return null;
    }
    return digits;
  }

  /// Converts Arabic-Indic (`٠-٩`) and Eastern Arabic-Indic (`۰-۹`) digits
  /// to ASCII (`0-9`).
  static String _toAsciiDigits(String input) {
    final buffer = StringBuffer();
    for (final codeUnit in input.codeUnits) {
      if (codeUnit >= 0x0660 && codeUnit <= 0x0669) {
        buffer.writeCharCode(0x30 + (codeUnit - 0x0660));
      } else if (codeUnit >= 0x06F0 && codeUnit <= 0x06F9) {
        buffer.writeCharCode(0x30 + (codeUnit - 0x06F0));
      } else {
        buffer.writeCharCode(codeUnit);
      }
    }
    return buffer.toString();
  }

  /// Builds a polite Arabic absence notification message for a student's guardian.
  static String buildAbsenceMessage({
    required String studentName,
    required DateTime sessionDate,
    String? guardianName,
    String? className,
    int session = 1,
    String? schoolName,
    String? note,
  }) {
    final cleanStudent = studentName.trim();
    final cleanGuardian = guardianName?.trim();
    final cleanClass = className?.trim();
    final cleanSchool = schoolName?.trim();
    final cleanNote = note?.trim();

    final dateStr =
        '${sessionDate.year.toString().padLeft(4, '0')}/'
        '${sessionDate.month.toString().padLeft(2, '0')}/'
        '${sessionDate.day.toString().padLeft(2, '0')}';

    final buffer = StringBuffer();

    if (cleanGuardian != null && cleanGuardian.isNotEmpty) {
      buffer.writeln('السلام عليكم $cleanGuardian،');
      buffer.write('نُعلمكم بتغيب ابنكم ($cleanStudent) ');
    } else {
      buffer.writeln('السلام عليكم ولي أمر الطالب ($cleanStudent)،');
      buffer.write('نُعلمكم بتغيبه ');
    }

    if (cleanClass != null && cleanClass.isNotEmpty) {
      buffer.write('عن حصة القرآن الكريم في حلقة ($cleanClass) ');
    } else {
      buffer.write('عن حصة القرآن الكريم ');
    }

    buffer.write('بتاريخ $dateStr');
    if (session > 1) {
      buffer.write(' (الحصة $session)');
    }
    buffer.write('.');

    if (cleanNote != null && cleanNote.isNotEmpty) {
      buffer.write('\nملاحظة: $cleanNote');
    }

    buffer.write('\nنسأل الله له التوفيق والسداد.');

    if (cleanSchool != null && cleanSchool.isNotEmpty) {
      buffer.write('\n— $cleanSchool');
    }

    return buffer.toString();
  }

  /// Builds the `https://wa.me/<digits>?text=...` URI.
  static Uri buildWhatsAppUri({
    required String normalizedPhone,
    required String message,
  }) {
    return Uri.https('wa.me', '/$normalizedPhone', {'text': message});
  }

  /// Normalizes [rawPhone] and launches WhatsApp externally with [message].
  ///
  /// Returns `true` if the external app was launched, `false` if the phone
  /// number is invalid or launching failed.
  static Future<bool> launchWhatsApp({
    required String? rawPhone,
    required String message,
    String defaultCountryCode = WhatsAppHelper.defaultCountryCode,
  }) async {
    final normalized = normalizePhoneNumber(
      rawPhone,
      defaultCountryCode: defaultCountryCode,
    );
    if (normalized == null) return false;

    final uri = buildWhatsAppUri(normalizedPhone: normalized, message: message);

    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
