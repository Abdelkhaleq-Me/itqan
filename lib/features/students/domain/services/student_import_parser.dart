import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:itqan/features/students/domain/models/student_import_row.dart';

class StudentImportParser {
  static List<StudentImportRow> parseCsvString(
    String csvString,
    Map<String, String> classNameToIdMap,
  ) {
    if (csvString.trim().isEmpty) return [];

    // Use Csv with autoDetect
    final csvCodec = Csv();
    final rows = csvCodec.decode(csvString);

    return parseRawRows(rows, classNameToIdMap);
  }

  static List<StudentImportRow> parseCsvBytes(
    List<int> bytes,
    Map<String, String> classNameToIdMap,
  ) {
    String content;
    try {
      content = utf8.decode(bytes);
    } catch (_) {
      content = latin1.decode(bytes);
    }
    return parseCsvString(content, classNameToIdMap);
  }

  static List<StudentImportRow> parseExcelBytes(
    List<int> bytes,
    Map<String, String> classNameToIdMap,
  ) {
    final excel = Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) return [];

    // Use the first non-empty sheet
    Sheet? selectedSheet;
    for (final table in excel.tables.values) {
      if (table.maxRows > 0) {
        selectedSheet = table;
        break;
      }
    }
    if (selectedSheet == null) return [];

    final rawRows = <List<dynamic>>[];
    for (final row in selectedSheet.rows) {
      final rowData = <dynamic>[];
      for (final cell in row) {
        if (cell == null) {
          rowData.add(null);
        } else {
          final val = cell.value;
          if (val is TextCellValue) {
            rowData.add(val.value);
          } else if (val is DateCellValue) {
            rowData.add(val.asDateTimeLocal());
          } else if (val is DateTimeCellValue) {
            rowData.add(val.asDateTimeLocal());
          } else if (val is IntCellValue) {
            rowData.add(val.value);
          } else if (val is DoubleCellValue) {
            rowData.add(val.value);
          } else {
            rowData.add(val?.toString());
          }
        }
      }
      rawRows.add(rowData);
    }

    return parseRawRows(rawRows, classNameToIdMap);
  }

  static List<StudentImportRow> parseRawRows(
    List<List<dynamic>> rawRows,
    Map<String, String> classNameToIdMap,
  ) {
    if (rawRows.isEmpty) return [];

    // Find header row (first non-empty row)
    int headerRowIndex = -1;
    for (int i = 0; i < rawRows.length; i++) {
      if (rawRows[i].any(
        (cell) => cell != null && cell.toString().trim().isNotEmpty,
      )) {
        headerRowIndex = i;
        break;
      }
    }

    if (headerRowIndex == -1) return [];

    final headerRow = rawRows[headerRowIndex]
        .map((cell) => cell?.toString().trim().toLowerCase() ?? '')
        .toList();

    int colFullName = -1;
    int colBirthDate = -1;
    int colGuardianName = -1;
    int colGuardianPhone = -1;
    int colClassName = -1;

    for (int c = 0; c < headerRow.length; c++) {
      final h = headerRow[c];
      if (h.contains('phone') ||
          h.contains('هاتف') ||
          h.contains('موبايل') ||
          h.contains('جوال') ||
          h.contains('رقم الولي')) {
        colGuardianPhone = c;
      } else if (h.contains('guardian') ||
          h.contains('ولي') ||
          h.contains('الولي') ||
          h.contains('الأمر') ||
          h.contains('الاب') ||
          h.contains('الأب')) {
        colGuardianName = c;
      } else if (h.contains('birth') ||
          h.contains('تاريخ') ||
          h.contains('الميلاد') ||
          h.contains('الازدياد')) {
        colBirthDate = c;
      } else if (h.contains('class') ||
          h.contains('الطبقة') ||
          h.contains('الصف') ||
          h.contains('الحلقة') ||
          h.contains('فوج')) {
        colClassName = c;
      } else if ((h.contains('full_name') ||
              h.contains('fullname') ||
              h.contains('الاسم') ||
              h.contains('اسم الطالب') ||
              h.contains('الطالب')) &&
          !h.contains('رقم') &&
          !h.contains('حالة')) {
        colFullName = c;
      }
    }

    // Default column fallback if NO header was matched by keyword (e.g. raw headerless data)
    final anyHeaderMatched =
        colFullName != -1 ||
        colBirthDate != -1 ||
        colGuardianName != -1 ||
        colGuardianPhone != -1 ||
        colClassName != -1;

    if (!anyHeaderMatched) {
      if (headerRow.isNotEmpty) colFullName = 0;
      if (headerRow.length > 1) colBirthDate = 1;
      if (headerRow.length > 2) colGuardianName = 2;
      if (headerRow.length > 3) colGuardianPhone = 3;
      if (headerRow.length > 4) colClassName = 4;
    } else if (colFullName == -1) {
      // If some headers matched but student full name was unmapped,
      // fallback to the first unclaimed column
      final claimed = {
        colBirthDate,
        colGuardianName,
        colGuardianPhone,
        colClassName,
      };
      for (int c = 0; c < headerRow.length; c++) {
        if (!claimed.contains(c)) {
          colFullName = c;
          break;
        }
      }
    }

    // Build normalized class lookup map (trimmed lowercase name -> id)
    final normalizedClassMap = <String, String>{};
    for (final entry in classNameToIdMap.entries) {
      normalizedClassMap[_normalizeString(entry.key)] = entry.value;
    }

    final parsedRows = <StudentImportRow>[];

    // Process data rows
    for (int r = headerRowIndex + 1; r < rawRows.length; r++) {
      final row = rawRows[r];
      // Skip empty rows
      if (row.every((cell) => cell == null || cell.toString().trim().isEmpty)) {
        continue;
      }

      final errors = <String>[];

      // 1. Full name (Required)
      String fullName = '';
      if (colFullName >= 0 && colFullName < row.length) {
        fullName = row[colFullName]?.toString().trim() ?? '';
      }
      if (fullName.isEmpty) {
        errors.add('الاسم الكامل مطلوب');
      }

      // 2. Birth date (Optional)
      dynamic rawBirthDateValue;
      if (colBirthDate >= 0 && colBirthDate < row.length) {
        rawBirthDateValue = row[colBirthDate];
      }
      final rawBirthDateStr = rawBirthDateValue?.toString().trim();
      DateTime? parsedBirthDate;
      if (rawBirthDateValue != null &&
          rawBirthDateStr != null &&
          rawBirthDateStr.isNotEmpty) {
        parsedBirthDate = _parseDate(rawBirthDateValue);
        if (parsedBirthDate == null) {
          errors.add(
            'صيغة تاريخ الميلاد غير صالحة (مثال: 2015-06-15 أو 15/06/2015)',
          );
        }
      }

      // 3. Guardian name (Optional)
      String? guardianName;
      if (colGuardianName >= 0 && colGuardianName < row.length) {
        final val = row[colGuardianName]?.toString().trim();
        if (val != null && val.isNotEmpty) guardianName = val;
      }

      // 4. Guardian phone (Optional)
      String? guardianPhone;
      if (colGuardianPhone >= 0 && colGuardianPhone < row.length) {
        final val = row[colGuardianPhone]?.toString().trim();
        if (val != null && val.isNotEmpty) guardianPhone = val;
      }

      // 5. Class name (Optional: unassigned allowed, but if specified must match existing class)
      String? className;
      String? resolvedClassId;
      if (colClassName >= 0 && colClassName < row.length) {
        final val = row[colClassName]?.toString().trim();
        if (val != null && val.isNotEmpty) className = val;
      }

      if (className != null && className.isNotEmpty) {
        final norm = _normalizeString(className);
        if (normalizedClassMap.containsKey(norm)) {
          resolvedClassId = normalizedClassMap[norm];
        } else {
          errors.add('الطبقة غير موجودة: "$className"');
        }
      }

      parsedRows.add(
        StudentImportRow(
          rowNumber: r + 1,
          fullName: fullName,
          rawBirthDate: rawBirthDateStr,
          parsedBirthDate: parsedBirthDate,
          guardianName: guardianName,
          guardianPhone: guardianPhone,
          className: className,
          resolvedClassId: resolvedClassId,
          errors: errors,
        ),
      );
    }

    return parsedRows;
  }

  static String _normalizeString(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u0652]'), '') // remove tashkeel
        .replaceAll('إ', 'ا')
        .replaceAll('أ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is DateTime) return value;

    if (value is num) {
      // Excel serial date number
      final intDays = value.toInt();
      if (intDays > 1000) {
        return DateTime(1899, 12, 30).add(Duration(days: intDays));
      }
    }

    final s = value.toString().trim();
    if (s.isEmpty) return null;

    // Try ISO YYYY-MM-DD
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso;

    // Try DD/MM/YYYY or DD-MM-YYYY
    final dmyRegex = RegExp(r'^(\d{1,2})[\/\.-](\d{1,2})[\/\.-](\d{4})$');
    final match = dmyRegex.firstMatch(s);
    if (match != null) {
      final day = int.tryParse(match.group(1)!);
      final month = int.tryParse(match.group(2)!);
      final year = int.tryParse(match.group(3)!);
      if (day != null && month != null && year != null) {
        if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
          return DateTime(year, month, day);
        }
      }
    }

    // Try YYYY/MM/DD or YYYY-MM-DD
    final ymdRegex = RegExp(r'^(\d{4})[\/\.-](\d{1,2})[\/\.-](\d{1,2})$');
    final ymdMatch = ymdRegex.firstMatch(s);
    if (ymdMatch != null) {
      final year = int.tryParse(ymdMatch.group(1)!);
      final month = int.tryParse(ymdMatch.group(2)!);
      final day = int.tryParse(ymdMatch.group(3)!);
      if (year != null && month != null && day != null) {
        if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
          return DateTime(year, month, day);
        }
      }
    }

    return null;
  }
}
