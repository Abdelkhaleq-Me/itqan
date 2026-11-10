import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/l10n/app_localizations.dart';

class MemorizationMapGrid extends ConsumerWidget {
  final List<(int, int)> memorizedRanges;

  const MemorizationMapGrid({super.key, required this.memorizedRanges});

  bool _isAyahMemorized(int ayahId) {
    for (final range in memorizedRanges) {
      if (ayahId >= range.$1 && ayahId <= range.$2) {
        return true;
      }
    }
    return false;
  }

  bool _isThumnMemorized(QuranRepository repo, int thumnIndex) {
    final range = repo.getThumnRange(thumnIndex);
    for (var a = range.$1; a <= range.$2; a++) {
      if (!_isAyahMemorized(a)) return false;
    }
    return true;
  }

  int _countMemorizedThumnsInHizb(QuranRepository repo, int hizb) {
    int count = 0;
    final firstThumn = (hizb - 1) * 8 + 1;
    for (var t = 0; t < 8; t++) {
      if (_isThumnMemorized(repo, firstThumn + t)) {
        count++;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.watch(quranRepositoryProvider);

    if (!repo.isInitialized) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }

    int fullHizbs = 0;
    int partialThumns = 0;
    for (var h = 1; h <= 60; h++) {
      final thumns = _countMemorizedThumnsInHizb(repo, h);
      if (thumns == 8) {
        fullHizbs++;
      } else {
        partialThumns += thumns;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Progress Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.primaryGreen.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.menu_book_rounded, color: AppTheme.primaryGreen),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.totalHizbsProgress(fullHizbs, partialThumns),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreenDark,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem(AppTheme.primaryGreen, 'مكتمل (8/8)'),
            const SizedBox(width: 16),
            _buildLegendItem(Colors.amber.shade700, 'قيد الحفظ (1-7)'),
            const SizedBox(width: 16),
            _buildLegendItem(Colors.grey.shade300, 'غير مبدوء'),
          ],
        ),

        const SizedBox(height: 16),

        // 60-Hizb Grid
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: 60,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.95,
          ),
          itemBuilder: (context, index) {
            final hizbNo = index + 1;
            final thumnsCount = _countMemorizedThumnsInHizb(repo, hizbNo);
            final isComplete = thumnsCount == 8;
            final isPartial = thumnsCount > 0 && thumnsCount < 8;

            Color bgColor;
            Color textColor;
            Color borderColor;

            if (isComplete) {
              bgColor = AppTheme.primaryGreen;
              textColor = Colors.white;
              borderColor = AppTheme.primaryGreenDark;
            } else if (isPartial) {
              bgColor = Colors.amber.shade100;
              textColor = Colors.brown.shade900;
              borderColor = Colors.amber.shade600;
            } else {
              bgColor = Colors.grey.shade50;
              textColor = Colors.grey.shade700;
              borderColor = Colors.grey.shade300;
            }

            return Material(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: () => _showHizbDetails(context, repo, hizbNo, l10n),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor, width: 1.2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$hizbNo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isComplete
                            ? 'كامل'
                            : (isPartial ? '$thumnsCount/8' : '—'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  void _showHizbDetails(
    BuildContext context,
    QuranRepository repo,
    int hizbNo,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final firstThumn = (hizbNo - 1) * 8 + 1;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.auto_stories_rounded,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.hizbDetailsTitle(hizbNo),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreenDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: 8,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (c, i) {
                      final globalThumn = firstThumn + i;
                      final isMemorized = _isThumnMemorized(repo, globalThumn);
                      final range = repo.getThumnRange(globalThumn);
                      final rangeText = repo.formatAyahRange(
                        range.$1,
                        range.$2,
                      );
                      final rubIndex = ((globalThumn + 1) ~/ 2);

                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 4),
                        leading: CircleAvatar(
                          radius: 14,
                          backgroundColor: isMemorized
                              ? AppTheme.primaryGreen
                              : Colors.grey.shade200,
                          foregroundColor: isMemorized
                              ? Colors.white
                              : Colors.grey.shade700,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          rangeText,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: Text(
                          'الثمن $globalThumn • الربع $rubIndex',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isMemorized
                                ? AppTheme.primaryGreen.withValues(alpha: 0.15)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isMemorized
                                ? l10n.thumnMemorized
                                : l10n.thumnRemaining,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isMemorized
                                  ? AppTheme.primaryGreenDark
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
