import 'package:flutter/foundation.dart';
import 'package:itqan/core/export/file_saver.dart';
import 'package:printing/printing.dart';

class ExportManager {
  /// Shares or prints a PDF file using the Printing plugin.
  static Future<void> sharePdf({
    required Uint8List bytes,
    required String filename,
    String? subject,
  }) async {
    await Printing.sharePdf(bytes: bytes, filename: filename, subject: subject);
  }

  /// Saves or shares bytes to an Excel file (triggers browser download on Web, invokes native share on mobile/desktop).
  static Future<void> shareExcel({
    required List<int> bytes,
    required String filename,
    String? subject,
  }) async {
    await saveOrShareFile(
      bytes: bytes,
      filename: filename,
      mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      subject: subject,
    );
  }
}
