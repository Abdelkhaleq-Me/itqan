// supabase/seed/generate_warsh_seed.dart
// Script to generate Warsh Quran seed CSV and JSON files
// Reference: Warsh 'an Nafi' (Al-Azraq transmission) - 2nd Medinan Count (العد المدني الأخير)
// King Fahd Glorious Quran Printing Complex & Algerian Quran standards

import 'dart:convert';
import 'dart:io';

void main() {
  stdout.writeln('=== توليد بيانات مرجع القرآن الكريم برواية ورش عن نافع ===');

  // 1. Locate source canonical dataset
  final scriptDir = File(Platform.script.toFilePath()).parent;
  final dataFile = File('${scriptDir.path}/data/canonical_warsh_data.json');

  if (!dataFile.existsSync()) {
    stderr.writeln('Error: Canonical data file not found at ${dataFile.path}');
    exit(1);
  }

  final rawJson =
      jsonDecode(dataFile.readAsStringSync()) as Map<String, dynamic>;
  final surahs = (rawJson['surahs'] as List).cast<Map<String, dynamic>>();
  final ayahs = (rawJson['ayahs'] as List).cast<Map<String, dynamic>>();

  // 2. Perform rigorous validation assertions
  stdout.writeln('التحقق من صحة القواعد الشرعية والعددية لورش...');
  assert(surahs.length == 114, 'يجب أن يكون عدد السور 114 سورة');
  assert(
    ayahs.length == 6214,
    'يجب أن يكون إجمالي آيات ورش 6214 آية (العد المدني الأخير)',
  );

  // Validate Al-Fatiha
  final fatiha = surahs.firstWhere((s) => s['surah_no'] == 1);
  assert(fatiha['ayah_count'] == 7, 'الفاتحة 7 آيات');
  assert(fatiha['first_ayah_id'] == 1, 'بداية الفاتحة بالآية رقم 1');

  // Validate Al-Baqarah
  final baqarah = surahs.firstWhere((s) => s['surah_no'] == 2);
  assert(baqarah['ayah_count'] == 285, 'البقرة 285 آية في العد المدني الأخير');
  assert(baqarah['first_ayah_id'] == 8, 'بداية البقرة بالآية رقم 8');

  // Validate thumns & pages
  int maxThumn = 0;
  int minThumn = 999;
  int maxPage = 0;
  int minPage = 999;
  final thumnCounts = <int, int>{};

  for (final a in ayahs) {
    final t = a['thumn'] as int;
    final p = a['page'] as int;

    if (t > maxThumn) maxThumn = t;
    if (t < minThumn) minThumn = t;
    if (p > maxPage) maxPage = p;
    if (p < minPage) minPage = p;

    thumnCounts[t] = (thumnCounts[t] ?? 0) + 1;
  }

  assert(
    minThumn == 1 && maxThumn == 480,
    'عدد الأثمان يجب أن يكون بالضبط 480 ثمناً',
  );
  assert(thumnCounts.length == 480, 'كل ثمن من الـ 480 يجب أن يحتوي على آيات');
  assert(minPage == 1 && maxPage == 604, 'عدد الصفحات يجب أن يكون 604 صفحات');

  stdout.writeln('تم التحقق بنجاح: 114 سورة، 6214 آية، 480 ثمناً، 604 صفحات.');

  // 3. Generate supabase/seed/surahs_warsh.csv
  final surahsCsvFile = File('${scriptDir.path}/surahs_warsh.csv');
  final surahsCsvBuf = StringBuffer();
  surahsCsvBuf.writeln(
    '# المصدر: مجمع الملك فهد لطباعة المصحف الشريف - رواية ورش عن نافع - العد المدني الأخير (6214 آية)',
  );
  surahsCsvBuf.writeln('surah_no,name_ar,ayah_count,first_ayah_id');
  for (final s in surahs) {
    surahsCsvBuf.writeln(
      '${s['surah_no']},${s['name_ar']},${s['ayah_count']},${s['first_ayah_id']}',
    );
  }
  surahsCsvFile.writeAsStringSync(surahsCsvBuf.toString());
  stdout.writeln('تم إنشاء: ${surahsCsvFile.path} (${surahs.length} سورة)');

  // 4. Generate supabase/seed/ayahs_warsh.csv
  final ayahsCsvFile = File('${scriptDir.path}/ayahs_warsh.csv');
  final ayahsCsvBuf = StringBuffer();
  ayahsCsvBuf.writeln(
    '# المصدر: مجمع الملك فهد لطباعة المصحف الشريف - رواية ورش عن نافع (6214 آية و480 ثمناً و604 صفحات)',
  );
  ayahsCsvBuf.writeln('ayah_id,surah_no,ayah_no,thumn,page');
  for (final a in ayahs) {
    ayahsCsvBuf.writeln(
      '${a['ayah_id']},${a['surah_no']},${a['ayah_no']},${a['thumn']},${a['page']}',
    );
  }
  ayahsCsvFile.writeAsStringSync(ayahsCsvBuf.toString());
  stdout.writeln('تم إنشاء: ${ayahsCsvFile.path} (${ayahs.length} آية)');

  // 5. Generate assets/quran/surahs_warsh.json
  final projectRoot = scriptDir.parent.parent;
  final quranAssetsDir = Directory('${projectRoot.path}/assets/quran');
  if (!quranAssetsDir.existsSync()) {
    quranAssetsDir.createSync(recursive: true);
  }

  final surahsJsonFile = File('${quranAssetsDir.path}/surahs_warsh.json');
  final surahsJsonContent = const JsonEncoder.withIndent('  ').convert({
    'source': 'مجمع الملك فهد لطباعة المصحف الشريف - رواية ورش عن نافع (العد المدني الأخير)',
    'narration': 'warsh_an_nafi',
    'total_surahs': surahs.length,
    'total_ayahs': ayahs.length,
    'surahs': surahs,
  });
  surahsJsonFile.writeAsStringSync(surahsJsonContent);
  stdout.writeln('تم إنشاء: ${surahsJsonFile.path}');

  // 6. Generate assets/quran/ayahs_warsh.json
  final ayahsJsonFile = File('${quranAssetsDir.path}/ayahs_warsh.json');
  final ayahsJsonContent = const JsonEncoder.withIndent('  ').convert({
    'source': 'مجمع الملك فهد لطباعة المصحف الشريف - رواية ورش عن نافع (العد المدني الأخير)',
    'narration': 'warsh_an_nafi',
    'total_ayahs': ayahs.length,
    'total_thumns': 480,
    'total_rubs': 240,
    'total_hizbs': 60,
    'total_pages': 604,
    'ayahs': ayahs,
  });
  ayahsJsonFile.writeAsStringSync(ayahsJsonContent);
  stdout.writeln('تم إنشاء: ${ayahsJsonFile.path}');

  stdout.writeln('اكتمل توليد جميع الملفات بنجاح!');
}
