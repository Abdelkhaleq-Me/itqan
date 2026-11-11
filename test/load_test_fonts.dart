import 'dart:io';

import 'package:flutter/services.dart';

/// Loads bundled Tajawal font files into Flutter Test engine.
Future<void> loadTajawalFonts() async {
  final fontLoader = FontLoader('Tajawal');

  final regularBytes = await File('assets/fonts/Tajawal-Regular.ttf')
      .readAsBytes();
  fontLoader.addFont(Future.value(ByteData.view(regularBytes.buffer)));

  final mediumBytes = await File('assets/fonts/Tajawal-Medium.ttf')
      .readAsBytes();
  fontLoader.addFont(Future.value(ByteData.view(mediumBytes.buffer)));

  final boldBytes = await File('assets/fonts/Tajawal-Bold.ttf').readAsBytes();
  fontLoader.addFont(Future.value(ByteData.view(boldBytes.buffer)));

  await fontLoader.load();
}
