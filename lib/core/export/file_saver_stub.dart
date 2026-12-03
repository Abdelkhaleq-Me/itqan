Future<void> saveOrShareFile({
  required List<int> bytes,
  required String filename,
  required String mimeType,
  String? subject,
}) async {
  throw UnsupportedError(
    'Saving or sharing files is not supported on this platform.',
  );
}
