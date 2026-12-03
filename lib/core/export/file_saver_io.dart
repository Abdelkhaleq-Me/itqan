import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<void> saveOrShareFile({
  required List<int> bytes,
  required String filename,
  required String mimeType,
  String? subject,
}) async {
  final tempDir = await getTemporaryDirectory();
  final safeFilename = filename
      .replaceAll(RegExp(r'[/\\:*?"<>|]'), '_')
      .replaceAll('..', '_')
      .trim();
  final effectiveName = safeFilename.isEmpty ? 'report.xlsx' : safeFilename;
  final file = File('${tempDir.path}/$effectiveName');
  await file.writeAsBytes(bytes, flush: true);

  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: mimeType)],
      subject: subject,
      text: subject,
    ),
  );
}
