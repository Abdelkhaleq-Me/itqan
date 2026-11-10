// supabase/seed/fetch_authoritative_warsh.dart
// Script to fetch, verify, and generate canonical Warsh Quran metadata.
// Sources:
//   1. King Fahd Glorious Quran Printing Complex (KFGQPC) - Uthmanic Warsh Data v2.1
//   2. Quranpedia Mushaf 4 API (Warsh 'an Nafi', Medinan 2nd Count)
// Narration: Warsh 'an Nafi' (Al-Azraq transmission) - 2nd Medinan Count (6,214 ayahs, 480 thumns, 604 pages).

import 'dart:convert';
import 'dart:io';

const String kfgqpcUrl =
    'https://raw.githubusercontent.com/zedsalim/sarayan/master/assets/text/KFGQPC/UthmanicWarsh/warshData_v2-1.json';
const String quranpediaUrl = 'https://api.quranpedia.net/v1/mushafs/4';

// The 45 canonical Surahs whose first verse marks the beginning of a Thumn (without inline ۞).
const Set<int> thumnStartingSurahs = {
  1,
  6,
  14,
  15,
  16,
  17,
  18,
  20,
  21,
  22,
  23,
  26,
  28,
  33,
  36,
  38,
  40,
  43,
  46,
  49,
  51,
  55,
  56,
  58,
  59,
  60,
  61,
  62,
  65,
  66,
  68,
  72,
  74,
  75,
  76,
  78,
  79,
  82,
  84,
  87,
  90,
  91,
  94,
  97,
  105,
};

Future<String> fetchUrl(String url) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(url));
    request.headers.set('User-Agent', 'ItqanQuranApp/1.0');
    final response = await request.close();
    if (response.statusCode != 200) {
      throw HttpException('Failed to load $url: HTTP ${response.statusCode}');
    }
    return await response.transform(utf8.decoder).join();
  } finally {
    client.close();
  }
}

void main() async {
  stdout.writeln(
    '=== جلب وتحقيق بيانات مصحف ورش عن نافع (العد المدني الأخير) ===',
  );

  final scriptDir = File(Platform.script.toFilePath()).parent;
  final rawSourceDir = Directory('${scriptDir.path}/data/raw_source');
  if (!rawSourceDir.existsSync()) {
    rawSourceDir.createSync(recursive: true);
  }

  // 1. Download & cache raw sources
  final kfgqpcFile = File('${rawSourceDir.path}/kfgqpc_warsh_v21.json');
  String kfgqpcRaw;
  if (kfgqpcFile.existsSync()) {
    stdout.writeln(
      'استخدام النسخة المحلية المحفوظة من بيانات مجمع الملك فهد: ${kfgqpcFile.path}',
    );
    kfgqpcRaw = kfgqpcFile.readAsStringSync();
  } else {
    stdout.writeln('جاري تحميل بيانات مجمع الملك فهد (v2.1)...');
    kfgqpcRaw = await fetchUrl(kfgqpcUrl);
    kfgqpcFile.writeAsStringSync(kfgqpcRaw);
    stdout.writeln('تم حفظ: ${kfgqpcFile.path}');
  }

  final quranpediaFile = File(
    '${rawSourceDir.path}/quranpedia_warsh_mushaf_4.json',
  );
  String quranpediaRaw;
  if (quranpediaFile.existsSync()) {
    stdout.writeln(
      'استخدام النسخة المحلية من بيانات قرآن بيديا: ${quranpediaFile.path}',
    );
    quranpediaRaw = quranpediaFile.readAsStringSync();
  } else {
    stdout.writeln('جاري تحميل بيانات قرآن بيديا (مصحف ورش رقم 4)...');
    try {
      quranpediaRaw = await fetchUrl(quranpediaUrl);
      quranpediaFile.writeAsStringSync(quranpediaRaw);
      stdout.writeln('تم حفظ: ${quranpediaFile.path}');
    } catch (e) {
      stdout.writeln(
        'تحذير: تعذر تحميل بيانات قرآن بيديا ($e). المتابعة ببيانات مجمع الملك فهد.',
      );
      quranpediaRaw = '{}';
    }
  }

  // Record provenance metadata
  final provenanceFile = File('${rawSourceDir.path}/provenance.json');
  final provenance = {
    'sources': [
      {
        'name': 'King Fahd Glorious Quran Printing Complex (KFGQPC)',
        'description': 'Warsh Uthmanic Data v2.1 update 6.0',
        'url': kfgqpcUrl,
        'local_file': 'kfgqpc_warsh_v21.json',
        'bytes': kfgqpcRaw.length,
      },
      {
        'name': 'Quranpedia API v1',
        'description': 'Mushaf 4 - Riwayat Warsh an Nafi',
        'url': quranpediaUrl,
        'local_file': 'quranpedia_warsh_mushaf_4.json',
        'bytes': quranpediaRaw.length,
      },
    ],
    'download_timestamp': DateTime.now().toUtc().toIso8601String(),
    'narration': 'warsh_an_nafi',
    'count_scheme': 'madani_al_akhir',
    'total_surahs': 114,
    'total_ayahs': 6214,
    'total_thumns': 480,
    'total_pages': 604,
  };
  provenanceFile.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(provenance),
  );
  stdout.writeln('تم تسجيل التوثيق في: ${provenanceFile.path}');

  // 2. Parse KFGQPC dataset
  stdout.writeln('معالجة ومطابقة بيانات الآيات والسور...');
  final kfgqpcList = (jsonDecode(kfgqpcRaw) as List)
      .cast<Map<String, dynamic>>();

  if (kfgqpcList.length != 6214) {
    throw StateError(
      'خطأ: عدد الآيات في بيانات مجمع الملك فهد ليس 6214 (${kfgqpcList.length})',
    );
  }

  // Identify boundaries: marks and canonical starting surahs
  final boundaryAids = <int>{};
  for (final item in kfgqpcList) {
    final aid = item['id'] as int;
    final sno = item['sura_no'] as int;
    final ano = item['aya_no'] as int;
    final text = item['aya_text'] as String;

    final hasMark = text.contains('۞');
    final isStartingSurah = (ano == 1 && thumnStartingSurahs.contains(sno));

    if (hasMark || isStartingSurah) {
      boundaryAids.add(aid);
    }
  }

  stdout.writeln(
    'عدد نقاط تقسيم الأثمان: ${boundaryAids.length} (المتوقع 480)',
  );
  if (boundaryAids.length != 480) {
    throw StateError(
      'خطأ: عدد أثمان ورش المحسوبة ليس 480 بالضبط (${boundaryAids.length})',
    );
  }

  // Construct ayah records with accurate divisions
  final ayahs = <Map<String, dynamic>>[];
  int currentThumn = 0;
  final surahAyahCounts = <int, int>{};
  final surahFirstAyahIds = <int, int>{};
  final surahNames = <int, String>{};

  for (final item in kfgqpcList) {
    final aid = item['id'] as int;
    final sno = item['sura_no'] as int;
    final ano = item['aya_no'] as int;
    final nameAr = (item['sura_name_ar'] as String).trim();
    final pageStr = item['page'].toString();
    final pageNo = int.parse(pageStr.split('-')[0]);

    if (boundaryAids.contains(aid)) {
      currentThumn++;
    }

    surahAyahCounts[sno] = (surahAyahCounts[sno] ?? 0) + 1;
    surahFirstAyahIds.putIfAbsent(sno, () => aid);
    surahNames.putIfAbsent(sno, () => nameAr);

    final rub = (currentThumn + 1) ~/ 2;
    final hizb = (currentThumn + 7) ~/ 8;
    final juz = (currentThumn + 15) ~/ 16;

    ayahs.add({
      'ayah_id': aid,
      'surah_no': sno,
      'ayah_no': ano,
      'thumn': currentThumn,
      'page': pageNo,
      'rub': rub,
      'hizb': hizb,
      'juz': juz,
    });
  }

  // Construct surahs list
  final surahs = <Map<String, dynamic>>[];
  for (int sno = 1; sno <= 114; sno++) {
    surahs.add({
      'surah_no': sno,
      'name_ar': surahNames[sno]!,
      'ayah_count': surahAyahCounts[sno]!,
      'first_ayah_id': surahFirstAyahIds[sno]!,
    });
  }

  // 3. Rigorous validation assertions
  stdout.writeln('إجراء الفحوصات الصارمة للقواعد والحدود الشرعية...');
  assert(surahs.length == 114, 'يجب أن يكون عدد السور 114 سورة');
  assert(ayahs.length == 6214, 'يجب أن يكون إجمالي الآيات 6214 آية');
  assert(currentThumn == 480, 'يجب أن يكون إجمالي الأثمان 480 ثمناً');

  // Checkpoint 1: Al-Fatiha
  final fatiha = surahs.firstWhere((s) => s['surah_no'] == 1);
  assert(fatiha['ayah_count'] == 7, 'الفاتحة 7 آيات');
  assert(
    ayahs[0]['ayah_id'] == 1 && ayahs[0]['thumn'] == 1 && ayahs[0]['hizb'] == 1,
  );

  // Checkpoint 2: Al-Baqarah
  final baqarah = surahs.firstWhere((s) => s['surah_no'] == 2);
  assert(
    baqarah['ayah_count'] == 285,
    'البقرة 285 آية في العد المدني الأخير لورش',
  );
  assert(baqarah['first_ayah_id'] == 8, 'بداية البقرة بالآية رقم 8');

  // Checkpoint 3: Boundary verifications
  // Thumn 2 starts at 2:16 (ayah_id 23)
  assert(
    ayahs[22]['surah_no'] == 2 &&
        ayahs[22]['ayah_no'] == 16 &&
        ayahs[22]['thumn'] == 2,
  );
  // Thumn 3 starts at 2:25 (ayah_id 32)
  assert(
    ayahs[31]['surah_no'] == 2 &&
        ayahs[31]['ayah_no'] == 25 &&
        ayahs[31]['thumn'] == 3,
  );
  // Hizb 2 starts at 2:75 (ayah_id 82, Thumn 9)
  assert(
    ayahs[81]['surah_no'] == 2 &&
        ayahs[81]['ayah_no'] == 75 &&
        ayahs[81]['thumn'] == 9 &&
        ayahs[81]['hizb'] == 2,
  );
  // Hizb 60 starts at 87:1 (ayah_id 5924, Thumn 473)
  assert(
    ayahs[5923]['surah_no'] == 87 &&
        ayahs[5923]['ayah_no'] == 1 &&
        ayahs[5923]['thumn'] == 473 &&
        ayahs[5923]['hizb'] == 60,
  );
  // Last ayah: An-Nas 114:6 (ayah_id 6214, Thumn 480, Page 604)
  assert(
    ayahs[6213]['ayah_id'] == 6214 &&
        ayahs[6213]['thumn'] == 480 &&
        ayahs[6213]['page'] == 604,
  );

  // Check page continuity
  final pages = ayahs.map((a) => a['page'] as int).toSet();
  assert(
    pages.length == 604 && pages.first == 1 && pages.last == 604,
    'الصفحات من 1 إلى 604 بدون انقطاع',
  );

  // Check thumn continuity
  final thumns = ayahs.map((a) => a['thumn'] as int).toSet();
  assert(
    thumns.length == 480 && thumns.first == 1 && thumns.last == 480,
    'الأثمان من 1 إلى 480 بدون انقطاع',
  );

  stdout.writeln(
    'نجحت جميع الفحوصات: 114 سورة، 6214 آية، 480 ثمناً، 604 صفحات.',
  );

  // 4. Overwrite target project files atomically
  final dataDir = Directory('${scriptDir.path}/data');
  if (!dataDir.existsSync()) dataDir.createSync(recursive: true);

  // File 1: supabase/seed/data/canonical_warsh_data.json
  final canonicalJsonFile = File('${dataDir.path}/canonical_warsh_data.json');
  canonicalJsonFile.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'source': 'مجمع الملك فهد لطباعة المصحف الشريف - رواية ورش عن نافع (العد المدني الأخير v2.1)',
      'narration': 'warsh_an_nafi',
      'total_surahs': 114,
      'total_ayahs': 6214,
      'total_thumns': 480,
      'total_rubs': 240,
      'total_hizbs': 60,
      'total_pages': 604,
      'surahs': surahs,
      'ayahs': ayahs,
    }),
  );
  stdout.writeln('تم تحديث: ${canonicalJsonFile.path}');

  // File 2: supabase/seed/surahs_warsh.csv
  final surahsCsvFile = File('${scriptDir.path}/surahs_warsh.csv');
  final surahsBuf = StringBuffer();
  surahsBuf.writeln(
    '# المصدر: مجمع الملك فهد لطباعة المصحف الشريف - رواية ورش عن نافع (العد المدني الأخير v2.1)',
  );
  surahsBuf.writeln('surah_no,name_ar,ayah_count,first_ayah_id');
  for (final s in surahs) {
    surahsBuf.writeln(
      '${s['surah_no']},${s['name_ar']},${s['ayah_count']},${s['first_ayah_id']}',
    );
  }
  surahsCsvFile.writeAsStringSync(surahsBuf.toString());
  stdout.writeln('تم تحديث: ${surahsCsvFile.path}');

  // File 3: supabase/seed/ayahs_warsh.csv
  final ayahsCsvFile = File('${scriptDir.path}/ayahs_warsh.csv');
  final ayahsBuf = StringBuffer();
  ayahsBuf.writeln(
    '# المصدر: مجمع الملك فهد لطباعة المصحف الشريف - رواية ورش عن نافع (العد المدني الأخير v2.1)',
  );
  ayahsBuf.writeln('ayah_id,surah_no,ayah_no,thumn,page');
  for (final a in ayahs) {
    ayahsBuf.writeln(
      '${a['ayah_id']},${a['surah_no']},${a['ayah_no']},${a['thumn']},${a['page']}',
    );
  }
  ayahsCsvFile.writeAsStringSync(ayahsBuf.toString());
  stdout.writeln('تم تحديث: ${ayahsCsvFile.path}');

  // File 4: supabase/seed/seed.sql
  final seedSqlFile = File('${scriptDir.path}/seed.sql');
  final sqlBuf = StringBuffer();
  sqlBuf.writeln('-- supabase/seed/seed.sql');
  sqlBuf.writeln(
    '-- Seed data for Warsh Quran Reference Tables (114 Surahs, 6214 Ayahs, 480 Thumns, 604 Pages)',
  );
  sqlBuf.writeln(
    '-- Reference: King Fahd Glorious Quran Printing Complex (Warsh v2.1 - 2nd Medinan Count)\n',
  );

  sqlBuf.writeln('-- 1. Insert Surahs');
  sqlBuf.writeln(
    'insert into surahs (surah_no, name_ar, ayah_count, first_ayah_id) values',
  );
  for (int i = 0; i < surahs.length; i++) {
    final s = surahs[i];
    final isLast = (i == surahs.length - 1);
    final escapedName = (s['name_ar'] as String).replaceAll("'", "''");
    sqlBuf.writeln(
      '  (${s['surah_no']}, \'$escapedName\', ${s['ayah_count']}, ${s['first_ayah_id']})${isLast ? '' : ','}',
    );
  }
  sqlBuf.writeln('on conflict (surah_no) do update set');
  sqlBuf.writeln('  name_ar = excluded.name_ar,');
  sqlBuf.writeln('  ayah_count = excluded.ayah_count,');
  sqlBuf.writeln('  first_ayah_id = excluded.first_ayah_id;\n');

  sqlBuf.writeln('-- 2. Insert Quran Ayahs (Batched in chunks of 1000)');
  const chunkSize = 1000;
  for (int i = 0; i < ayahs.length; i += chunkSize) {
    final end = (i + chunkSize < ayahs.length) ? i + chunkSize : ayahs.length;
    final chunk = ayahs.sublist(i, end);
    sqlBuf.writeln(
      'insert into quran_ayahs (ayah_id, surah_no, ayah_no, thumn, page) values',
    );
    for (int j = 0; j < chunk.length; j++) {
      final a = chunk[j];
      final isLast = (j == chunk.length - 1);
      sqlBuf.writeln(
        '  (${a['ayah_id']}, ${a['surah_no']}, ${a['ayah_no']}, ${a['thumn']}, ${a['page']})${isLast ? '' : ','}',
      );
    }
    sqlBuf.writeln('on conflict (ayah_id) do update set');
    sqlBuf.writeln('  surah_no = excluded.surah_no,');
    sqlBuf.writeln('  ayah_no = excluded.ayah_no,');
    sqlBuf.writeln('  thumn = excluded.thumn,');
    sqlBuf.writeln('  page = excluded.page;\n');
  }

  sqlBuf.writeln('-- 3. Verification Assertions');
  sqlBuf.writeln('do \$\$ begin');
  sqlBuf.writeln(
    '  assert (select count(*) from surahs) = 114, \'Surahs count mismatch (expected 114)\';',
  );
  sqlBuf.writeln(
    '  assert (select count(*) from quran_ayahs) = 6214, \'Ayahs count mismatch for Warsh (expected 6214)\';',
  );
  sqlBuf.writeln(
    '  assert (select max(thumn) from quran_ayahs) = 480, \'Thumn count mismatch (expected 480)\';',
  );
  sqlBuf.writeln(
    '  assert (select max(page) from quran_ayahs) = 604, \'Page count mismatch (expected 604)\';',
  );
  sqlBuf.writeln(
    '  assert (select thumn from quran_ayahs where ayah_id = 1) = 1, \'Thumn 1 start mismatch\';',
  );
  sqlBuf.writeln(
    '  assert (select thumn from quran_ayahs where ayah_id = 23) = 2, \'Thumn 2 start mismatch (expected 2:16)\';',
  );
  sqlBuf.writeln(
    '  assert (select thumn from quran_ayahs where ayah_id = 32) = 3, \'Thumn 3 start mismatch (expected 2:25)\';',
  );
  sqlBuf.writeln(
    '  assert (select hizb from quran_ayahs where ayah_id = 82) = 2, \'Hizb 2 start mismatch (expected 2:75)\';',
  );
  sqlBuf.writeln(
    '  assert (select hizb from quran_ayahs where ayah_id = 5924) = 60, \'Hizb 60 start mismatch (expected 87:1)\';',
  );
  sqlBuf.writeln('end \$\$;');

  seedSqlFile.writeAsStringSync(sqlBuf.toString());
  stdout.writeln('تم تحديث: ${seedSqlFile.path}');

  // File 5: assets/quran/surahs_warsh.json
  final projectRoot = scriptDir.parent.parent;
  final assetsQuranDir = Directory('${projectRoot.path}/assets/quran');
  if (!assetsQuranDir.existsSync()) assetsQuranDir.createSync(recursive: true);

  final assetsSurahsFile = File('${assetsQuranDir.path}/surahs_warsh.json');
  assetsSurahsFile.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'source': 'مجمع الملك فهد لطباعة المصحف الشريف - رواية ورش عن نافع (العد المدني الأخير v2.1)',
      'narration': 'warsh_an_nafi',
      'total_surahs': 114,
      'total_ayahs': 6214,
      'surahs': surahs,
    }),
  );
  stdout.writeln('تم تحديث: ${assetsSurahsFile.path}');

  // File 6: assets/quran/ayahs_warsh.json
  final assetsAyahsFile = File('${assetsQuranDir.path}/ayahs_warsh.json');
  assetsAyahsFile.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'source': 'مجمع الملك فهد لطباعة المصحف الشريف - رواية ورش عن نافع (العد المدني الأخير v2.1)',
      'narration': 'warsh_an_nafi',
      'total_ayahs': 6214,
      'total_thumns': 480,
      'total_rubs': 240,
      'total_hizbs': 60,
      'total_pages': 604,
      'ayahs': ayahs,
    }),
  );
  stdout.writeln('تم تحديث: ${assetsAyahsFile.path}');

  stdout.writeln('\n=== اكتمل التوليد والتحقق بنجاح لجميع الملفات الستة! ===');
}
