import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/data/quran/quran_repository.dart';

void main() {
  late QuranRepository repo;

  setUpAll(() {
    repo = QuranRepository();
    final surahsJson = File('assets/quran/surahs_warsh.json')
        .readAsStringSync();
    final ayahsJson = File('assets/quran/ayahs_warsh.json').readAsStringSync();
    repo.initFromJsonStrings(surahsJson: surahsJson, ayahsJson: ayahsJson);
  });

  group('QuranRepository Warsh Narration Integrity', () {
    test('Total counts match Warsh specification exactly', () {
      expect(repo.totalSurahs, 114);
      expect(repo.totalAyahs, 6214);
      expect(repo.totalThumns, 480);
      expect(repo.totalRubs, 240);
      expect(repo.totalHizbs, 60);
      expect(repo.totalPages, 604);
    });

    test('Al-Fatiha has 7 ayahs starting at ayah_id 1', () {
      final fatiha = repo.getSurah(1);
      expect(fatiha.nameAr, 'الفَاتِحة');
      expect(fatiha.ayahCount, 7);
      expect(fatiha.firstAyahId, 1);
      expect(fatiha.lastAyahId, 7);

      final ayah1 = repo.getAyahById(1);
      expect(ayah1.surahNo, 1);
      expect(ayah1.ayahNo, 1);
      expect(ayah1.thumn, 1);
      expect(ayah1.hizb, 1);
      expect(ayah1.page, 1);

      final ayah7 = repo.getAyahById(7);
      expect(ayah7.surahNo, 1);
      expect(ayah7.ayahNo, 7);
      expect(ayah7.thumn, 1);
    });

    test('Al-Baqarah has 285 ayahs in Warsh (Madani al-Akhir)', () {
      final baqarah = repo.getSurah(2);
      expect(baqarah.nameAr, 'البَقَرَة');
      expect(baqarah.ayahCount, 285);
      expect(baqarah.firstAyahId, 8);
      expect(baqarah.lastAyahId, 292);

      final b1 = repo.getAyahById(8);
      expect(b1.surahNo, 2);
      expect(b1.ayahNo, 1);

      final b285 = repo.getAyahById(292);
      expect(b285.surahNo, 2);
      expect(b285.ayahNo, 285);
    });

    test('An-Nas is surah 114 with 6 ayahs ending at ayah_id 6214', () {
      final nas = repo.getSurah(114);
      expect(nas.nameAr, 'النَّاس');
      expect(nas.ayahCount, 6);
      expect(nas.firstAyahId, 6209);
      expect(nas.lastAyahId, 6214);

      final lastAyah = repo.getAyahById(6214);
      expect(lastAyah.surahNo, 114);
      expect(lastAyah.ayahNo, 6);
      expect(lastAyah.thumn, 480);
      expect(lastAyah.hizb, 60);
      expect(lastAyah.rub, 240);
      expect(lastAyah.page, 604);
    });

    test(
      'Bidirectional conversion surah/ayah <-> ayah_id is fully lossless',
      () {
        final sampleAyahIds = [1, 7, 8, 25, 292, 293, 1000, 3000, 5000, 6214];
        for (final id in sampleAyahIds) {
          final (surahNo, ayahNo) = repo.getSurahAndAyah(id);
          final roundTripId = repo.getAyahId(surahNo, ayahNo);
          expect(roundTripId, id);
        }
      },
    );

    test('Division ranges: Thumn, Rub, Hizb, Page', () {
      final thumn1 = repo.getThumnRange(1);
      expect(thumn1.$1, 1);
      expect(thumn1.$2 >= thumn1.$1, isTrue);

      final thumn480 = repo.getThumnRange(480);
      expect(thumn480.$2, 6214);

      final hizb1 = repo.getHizbRange(1);
      expect(hizb1.$1, 1);

      final hizb60 = repo.getHizbRange(60);
      expect(hizb60.$2, 6214);

      final page1 = repo.getPageRange(1);
      expect(page1.$1, 1);

      final page604 = repo.getPageRange(604);
      expect(page604.$2, 6214);
    });

    test('formatAyahRange formats within and across surahs correctly', () {
      // Single ayah
      expect(repo.formatAyahRange(1, 1), 'الفَاتِحة: 1');

      // Range in same surah
      expect(repo.formatAyahRange(8, 25), 'البَقَرَة: 1 - 18');

      // Range across surahs
      expect(repo.formatAyahRange(1, 15), 'الفَاتِحة: 1 - البَقَرَة: 8');
    });

    test('Throws on invalid ranges and indices', () {
      expect(() => repo.getSurah(0), throwsArgumentError);
      expect(() => repo.getSurah(115), throwsArgumentError);
      expect(() => repo.getAyahById(0), throwsArgumentError);
      expect(() => repo.getAyahById(6215), throwsArgumentError);
      expect(() => repo.getThumnRange(0), throwsArgumentError);
      expect(() => repo.getThumnRange(481), throwsArgumentError);
      expect(() => repo.formatAyahRange(20, 10), throwsArgumentError);
    });
  });
}
