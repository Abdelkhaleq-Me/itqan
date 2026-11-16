import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/data/quran/models/ayah_model.dart';
import 'package:itqan/data/quran/models/surah_model.dart';

class QuranRepository {
  List<SurahModel> _surahs = [];
  List<AyahModel> _ayahs = [];

  final Map<int, SurahModel> _surahByNo = {};
  final Map<int, AyahModel> _ayahById = {};
  final Map<int, Map<int, AyahModel>> _ayahBySurahAndAyah = {};

  final Map<int, (int, int)> _thumnRanges = {};
  final Map<int, (int, int)> _rubRanges = {};
  final Map<int, (int, int)> _hizbRanges = {};
  final Map<int, (int, int)> _pageRanges = {};

  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  int get totalSurahs => _surahs.length;
  int get totalAyahs => _ayahs.length;
  int get totalThumns => 480;
  int get totalRubs => 240;
  int get totalHizbs => 60;
  int get totalPages => 604;

  List<SurahModel> getAllSurahs() => List.unmodifiable(_surahs);
  List<AyahModel> getAllAyahs() => List.unmodifiable(_ayahs);

  Future<void> initFromAssets({AssetBundle? bundle}) async {
    if (_isInitialized) return;

    final assetBundle = bundle ?? rootBundle;
    final surahsJson = await assetBundle.loadString(
      'assets/quran/surahs_warsh.json',
    );
    final ayahsJson = await assetBundle.loadString(
      'assets/quran/ayahs_warsh.json',
    );

    initFromJsonStrings(surahsJson: surahsJson, ayahsJson: ayahsJson);
  }

  void initFromJsonStrings({
    required String surahsJson,
    required String ayahsJson,
  }) {
    final surahsData = jsonDecode(surahsJson) as Map<String, dynamic>;
    final ayahsData = jsonDecode(ayahsJson) as Map<String, dynamic>;

    final surahList = (surahsData['surahs'] as List<dynamic>)
        .map((e) => SurahModel.fromMap(e as Map<String, dynamic>))
        .toList();

    final ayahList = (ayahsData['ayahs'] as List<dynamic>)
        .map((e) => AyahModel.fromMap(e as Map<String, dynamic>))
        .toList();

    initFromModels(surahs: surahList, ayahs: ayahList);
  }

  void initFromModels({
    required List<SurahModel> surahs,
    required List<AyahModel> ayahs,
  }) {
    _surahs = List.from(surahs)..sort((a, b) => a.surahNo.compareTo(b.surahNo));
    _ayahs = List.from(ayahs)..sort((a, b) => a.ayahId.compareTo(b.ayahId));

    _surahByNo.clear();
    for (final s in _surahs) {
      _surahByNo[s.surahNo] = s;
    }

    _ayahById.clear();
    _ayahBySurahAndAyah.clear();
    _thumnRanges.clear();
    _rubRanges.clear();
    _hizbRanges.clear();
    _pageRanges.clear();

    for (final a in _ayahs) {
      _ayahById[a.ayahId] = a;

      _ayahBySurahAndAyah.putIfAbsent(a.surahNo, () => {})[a.ayahNo] = a;

      // Track thumn ranges
      if (!_thumnRanges.containsKey(a.thumn)) {
        _thumnRanges[a.thumn] = (a.ayahId, a.ayahId);
      } else {
        final current = _thumnRanges[a.thumn]!;
        _thumnRanges[a.thumn] = (
          math.min(current.$1, a.ayahId),
          math.max(current.$2, a.ayahId),
        );
      }

      // Track rub ranges
      if (!_rubRanges.containsKey(a.rub)) {
        _rubRanges[a.rub] = (a.ayahId, a.ayahId);
      } else {
        final current = _rubRanges[a.rub]!;
        _rubRanges[a.rub] = (
          math.min(current.$1, a.ayahId),
          math.max(current.$2, a.ayahId),
        );
      }

      // Track hizb ranges
      if (!_hizbRanges.containsKey(a.hizb)) {
        _hizbRanges[a.hizb] = (a.ayahId, a.ayahId);
      } else {
        final current = _hizbRanges[a.hizb]!;
        _hizbRanges[a.hizb] = (
          math.min(current.$1, a.ayahId),
          math.max(current.$2, a.ayahId),
        );
      }

      // Track page ranges
      if (!_pageRanges.containsKey(a.page)) {
        _pageRanges[a.page] = (a.ayahId, a.ayahId);
      } else {
        final current = _pageRanges[a.page]!;
        _pageRanges[a.page] = (
          math.min(current.$1, a.ayahId),
          math.max(current.$2, a.ayahId),
        );
      }
    }

    _isInitialized = true;
  }

  SurahModel getSurah(int surahNo) {
    _ensureInitialized();
    final surah = _surahByNo[surahNo];
    if (surah == null) {
      throw ArgumentError('رقم السورة غير صحيح: $surahNo (المتاح: 1..114)');
    }
    return surah;
  }

  AyahModel getAyahById(int ayahId) {
    _ensureInitialized();
    final ayah = _ayahById[ayahId];
    if (ayah == null) {
      throw ArgumentError('معرف الآية غير صحيح: $ayahId (المتاح: 1..6214)');
    }
    return ayah;
  }

  AyahModel getAyah(int surahNo, int ayahNo) {
    _ensureInitialized();
    final surahMap = _ayahBySurahAndAyah[surahNo];
    final ayah = surahMap?[ayahNo];
    if (ayah == null) {
      throw ArgumentError('الآية غير موجودة: سورة $surahNo آية $ayahNo');
    }
    return ayah;
  }

  int getAyahId(int surahNo, int ayahNo) {
    return getAyah(surahNo, ayahNo).ayahId;
  }

  (int surahNo, int ayahNo) getSurahAndAyah(int ayahId) {
    final ayah = getAyahById(ayahId);
    return (ayah.surahNo, ayah.ayahNo);
  }

  (int fromAyahId, int toAyahId) getThumnRange(int thumn) {
    _ensureInitialized();
    final range = _thumnRanges[thumn];
    if (range == null) {
      throw ArgumentError('رقم الثمن غير صحيح: $thumn (المتاح: 1..480)');
    }
    return range;
  }

  (int fromAyahId, int toAyahId) getRubRange(int rub) {
    _ensureInitialized();
    final range = _rubRanges[rub];
    if (range == null) {
      throw ArgumentError('رقم الربع غير صحيح: $rub (المتاح: 1..240)');
    }
    return range;
  }

  (int fromAyahId, int toAyahId) getHizbRange(int hizb) {
    _ensureInitialized();
    final range = _hizbRanges[hizb];
    if (range == null) {
      throw ArgumentError('رقم الحزب غير صحيح: $hizb (المتاح: 1..60)');
    }
    return range;
  }

  (int fromAyahId, int toAyahId) getPageRange(int page) {
    _ensureInitialized();
    final range = _pageRanges[page];
    if (range == null) {
      throw ArgumentError('رقم الصفحة غير صحيح: $page (المتاح: 1..604)');
    }
    return range;
  }

  List<AyahModel> getAyahsForSurah(int surahNo) {
    _ensureInitialized();
    final surah = getSurah(surahNo);
    return _ayahs.sublist(surah.firstAyahId - 1, surah.lastAyahId);
  }

  List<AyahModel> getAyahsForThumn(int thumn) {
    final range = getThumnRange(thumn);
    return _ayahs.sublist(range.$1 - 1, range.$2);
  }

  List<AyahModel> getAyahsForHizb(int hizb) {
    final range = getHizbRange(hizb);
    return _ayahs.sublist(range.$1 - 1, range.$2);
  }

  List<AyahModel> getAyahsForPage(int page) {
    final range = getPageRange(page);
    return _ayahs.sublist(range.$1 - 1, range.$2);
  }

  String formatAyahWithSurah(int ayahId) {
    final ayah = getAyahById(ayahId);
    final surah = getSurah(ayah.surahNo);
    return '${surah.nameAr}: ${ayah.ayahNo}';
  }

  String formatAyahRange(int fromAyahId, int toAyahId) {
    if (fromAyahId > toAyahId) {
      throw ArgumentError(
        'بداية النطاق ($fromAyahId) أكبر من نهايته ($toAyahId)',
      );
    }

    final fromAyah = getAyahById(fromAyahId);
    final toAyah = getAyahById(toAyahId);

    final fromSurah = getSurah(fromAyah.surahNo);

    if (fromAyah.ayahId == toAyah.ayahId) {
      return '${fromSurah.nameAr}: ${fromAyah.ayahNo}';
    }

    if (fromAyah.surahNo == toAyah.surahNo) {
      return '${fromSurah.nameAr}: ${fromAyah.ayahNo} - ${toAyah.ayahNo}';
    }

    final toSurah = getSurah(toAyah.surahNo);
    return '${fromSurah.nameAr}: ${fromAyah.ayahNo} - ${toSurah.nameAr}: ${toAyah.ayahNo}';
  }

  int getAyahsCount(int fromAyahId, int toAyahId) {
    return (toAyahId - fromAyahId + 1).clamp(0, totalAyahs);
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError(
        'QuranRepository لم تتم تهيئته بعد. يرجى استدعاء initFromAssets() أولاً.',
      );
    }
  }
}

final quranRepositoryProvider = Provider<QuranRepository>((ref) {
  return QuranRepository();
});

final quranInitProvider = FutureProvider<QuranRepository>((ref) async {
  final repo = ref.watch(quranRepositoryProvider);
  if (!repo.isInitialized) {
    await repo.initFromAssets();
  }
  return repo;
});
