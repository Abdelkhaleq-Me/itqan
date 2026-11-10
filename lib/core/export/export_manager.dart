import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class ExportManager {
  /// Shares or prints a PDF file using the Printing plugin.
  static Future<void> sharePdf({
    required Uint8List bytes,
    required String filename,
    String? subject,
  }) async {
    await Printing.sharePdf(bytes: bytes, filename: filename, subject: subject);
  }

  /// Saves bytes to a temporary Excel file and invokes SharePlus.
  static Future<void> shareExcel({
    required List<int> bytes,
    required String filename,
    String? subject,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$filename');
    await file.writeAsBytes(bytes);

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        ],
        subject: subject,
        text: subject,
      ),
    );
  }
}
