import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

Future<void> saveOrShareFile({
  required List<int> bytes,
  required String filename,
  required String mimeType,
  String? subject,
}) async {
  final u8List = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  final blob = web.Blob(
    [u8List.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final url = web.URL.createObjectURL(blob);
  final safeFilename = filename
      .replaceAll(RegExp(r'[/\\:*?"<>|]'), '_')
      .replaceAll('..', '_')
      .trim();
  final effectiveName = safeFilename.isEmpty ? 'report.xlsx' : safeFilename;

  final doc = web.document;
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = effectiveName
    ..style.display = 'none';

  doc.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}
