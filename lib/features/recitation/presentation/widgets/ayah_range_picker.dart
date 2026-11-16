import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/data/quran/quran_repository.dart';
import 'package:itqan/l10n/app_localizations.dart';

class AyahRangePicker extends StatefulWidget {
  final QuranRepository quranRepo;
  final int initialFromAyahId;
  final int initialToAyahId;
  final void Function(int fromAyahId, int toAyahId) onRangeChanged;
  final bool enabled;

  const AyahRangePicker({
    super.key,
    required this.quranRepo,
    required this.initialFromAyahId,
    required this.initialToAyahId,
    required this.onRangeChanged,
    this.enabled = true,
  });

  @override
  State<AyahRangePicker> createState() => _AyahRangePickerState();
}

class _AyahRangePickerState extends State<AyahRangePicker> {
  late int _fromAyahId;
  late int _toAyahId;
  bool _isThumnMode = true;

  @override
  void initState() {
    super.initState();
    _fromAyahId = widget.initialFromAyahId.clamp(
      1,
      widget.quranRepo.totalAyahs,
    );
    _toAyahId = widget.initialToAyahId.clamp(
      _fromAyahId,
      widget.quranRepo.totalAyahs,
    );
  }

  @override
  void didUpdateWidget(covariant AyahRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFromAyahId != widget.initialFromAyahId ||
        oldWidget.initialToAyahId != widget.initialToAyahId) {
      _fromAyahId = widget.initialFromAyahId.clamp(
        1,
        widget.quranRepo.totalAyahs,
      );
      _toAyahId = widget.initialToAyahId.clamp(
        _fromAyahId,
        widget.quranRepo.totalAyahs,
      );
    }
  }

  void _updateRange(int newFrom, int newTo) {
    if (!widget.enabled) return;

    final clampedFrom = newFrom.clamp(1, widget.quranRepo.totalAyahs);
    final clampedTo = newTo.clamp(clampedFrom, widget.quranRepo.totalAyahs);

    setState(() {
      _fromAyahId = clampedFrom;
      _toAyahId = clampedTo;
    });

    widget.onRangeChanged(_fromAyahId, _toAyahId);
  }

  void _addAyahs(int count) {
    HapticFeedback.selectionClick();
    _updateRange(_fromAyahId, _toAyahId + count);
  }

  void _addThumn() {
    HapticFeedback.selectionClick();
    final toAyah = widget.quranRepo.getAyahById(_toAyahId);
    final nextThumn = (toAyah.thumn + 1).clamp(1, widget.quranRepo.totalThumns);
    final range = widget.quranRepo.getThumnRange(nextThumn);
    _updateRange(_fromAyahId, range.$2);
  }

  void _addTwoThumns() {
    HapticFeedback.selectionClick();
    final toAyah = widget.quranRepo.getAyahById(_toAyahId);
    final nextThumn = (toAyah.thumn + 2).clamp(1, widget.quranRepo.totalThumns);
    final range = widget.quranRepo.getThumnRange(nextThumn);
    _updateRange(_fromAyahId, range.$2);
  }

  void _selectThumn(int thumn) {
    HapticFeedback.selectionClick();
    final range = widget.quranRepo.getThumnRange(thumn);
    _updateRange(range.$1, range.$2);
  }

  Future<void> _pickSurahAndAyah({required bool isStart}) async {
    if (!widget.enabled) return;

    final l10n = AppLocalizations.of(context)!;
    final currentAyahId = isStart ? _fromAyahId : _toAyahId;
    final currentAyah = widget.quranRepo.getAyahById(currentAyahId);

    int selectedSurahNo = currentAyah.surahNo;
    int selectedAyahNo = currentAyah.ayahNo;

    final surahs = widget.quranRepo.getAllSurahs();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final result = await showModalBottomSheet<(int, int)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark
          ? theme.colorScheme.surfaceContainerHigh
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final sheetTheme = Theme.of(ctx);
        final isDarkSheet = sheetTheme.brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (context, setModalState) {
            final surah = widget.quranRepo.getSurah(selectedSurahNo);

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isStart ? l10n.pickRangeStart : l10n.pickRangeEnd,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: sheetTheme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),

                    // Surah Dropdown
                    DropdownButtonFormField<int>(
                      initialValue: selectedSurahNo,
                      dropdownColor: isDarkSheet
                          ? sheetTheme.colorScheme.surfaceContainerHigh
                          : Colors.white,
                      decoration: InputDecoration(
                        labelText: l10n.surahDropdownLabel,
                        border: const OutlineInputBorder(),
                      ),
                      items: surahs
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.surahNo,
                              child: Text('${s.surahNo}. ${s.nameAr}'),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            selectedSurahNo = val;
                            selectedAyahNo = 1;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // Ayah Stepper / Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          iconSize: 24,
                          onPressed: selectedAyahNo > 1
                              ? () {
                                  setModalState(() {
                                    selectedAyahNo--;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isDarkSheet
                                  ? sheetTheme
                                        .colorScheme
                                        .surfaceContainerHighest
                                  : AppTheme.surfaceWarm,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDarkSheet
                                    ? sheetTheme.colorScheme.outlineVariant
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                l10n.ayahOfTotalLabel(
                                  selectedAyahNo,
                                  surah.ayahCount,
                                ),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: sheetTheme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton.filledTonal(
                          iconSize: 24,
                          onPressed: selectedAyahNo < surah.ayahCount
                              ? () {
                                  setModalState(() {
                                    selectedAyahNo++;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: sheetTheme.colorScheme.primary,
                        foregroundColor: sheetTheme.colorScheme.onPrimary,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx, (selectedSurahNo, selectedAyahNo));
                      },
                      child: Text(l10n.confirmSelection),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      final newAyahId = widget.quranRepo.getAyahId(result.$1, result.$2);
      if (isStart) {
        _updateRange(newAyahId, _toAyahId < newAyahId ? newAyahId : _toAyahId);
      } else {
        _updateRange(
          _fromAyahId > newAyahId ? newAyahId : _fromAyahId,
          newAyahId,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fromAyah = widget.quranRepo.getAyahById(_fromAyahId);
    final toAyah = widget.quranRepo.getAyahById(_toAyahId);

    final fromSurah = widget.quranRepo.getSurah(fromAyah.surahNo);
    final toSurah = widget.quranRepo.getSurah(toAyah.surahNo);

    final ayahsCount = widget.quranRepo.getAyahsCount(_fromAyahId, _toAyahId);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mode Switcher Tabs
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.rangeModeThumn,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                    ),
                  ),
                ),
                selected: _isThumnMode,
                onSelected: (val) {
                  setState(() => _isThumnMode = true);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.rangeModeSurahAyah,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                    ),
                  ),
                ),
                selected: !_isThumnMode,
                onSelected: (val) {
                  setState(() => _isThumnMode = false);
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Main Range Summary Card
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark
                  ? theme.colorScheme.outline
                  : AppTheme.secondaryGreen.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          color: isDark ? AppColors.surfaceCardDark : Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Range Display (From -> To)
                Row(
                  children: [
                    // Start Position
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _pickSurahAndAyah(isStart: true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? theme.colorScheme.surfaceContainerHigh
                                : AppTheme.surfaceWarm,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? theme.colorScheme.outlineVariant
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.play_arrow_rounded,
                                    size: 16,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.rangeFromPrefix,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  fromSurah.nameAr,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              Text(
                                '${l10n.unitAyah} ${fromAyah.ayahNo}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons
                            .arrow_back_rounded, // Arabic RTL arrow points left
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                    ),

                    // End Position
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _pickSurahAndAyah(isStart: false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? theme.colorScheme.surfaceContainerHigh
                                : AppTheme.surfaceWarm,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? theme.colorScheme.outlineVariant
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.stop_rounded,
                                    size: 16,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.rangeToPrefix,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  toSurah.nameAr,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              Text(
                                '${l10n.unitAyah} ${toAyah.ayahNo}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Metrics Badges
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _Badge(
                      icon: Icons.format_list_numbered_rounded,
                      text: '$ayahsCount ${l10n.unitAyah}',
                      color: theme.colorScheme.primary,
                      isDark: isDark,
                    ),
                    _Badge(
                      icon: Icons.pie_chart_rounded,
                      text:
                          '${l10n.unitThumn} ${fromAyah.thumn}${fromAyah.thumn != toAyah.thumn ? ' - ${toAyah.thumn}' : ''}',
                      color: isDark
                          ? Colors.tealAccent.shade200
                          : Colors.teal.shade700,
                      isDark: isDark,
                    ),
                    _Badge(
                      icon: Icons.menu_book_rounded,
                      text: '${l10n.unitHizb} ${fromAyah.hizb}',
                      color: isDark
                          ? const Color(0xFF9FA8DA)
                          : Colors.indigo.shade700,
                      isDark: isDark,
                    ),
                    _Badge(
                      icon: Icons.auto_stories_rounded,
                      text:
                          '${l10n.unitPage} ${fromAyah.page}${fromAyah.page != toAyah.page ? ' - ${toAyah.page}' : ''}',
                      color: isDark
                          ? const Color(0xFFFFB74D)
                          : Colors.amber.shade900,
                      isDark: isDark,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Quick Controls
        if (_isThumnMode) ...[
          // Thumn Slider / Stepper
          Row(
            children: [
              IconButton.filledTonal(
                iconSize: 22,
                tooltip: l10n.thumnPreviousTooltip,
                onPressed: widget.enabled && fromAyah.thumn > 1
                    ? () => _selectThumn(fromAyah.thumn - 1)
                    : null,
                icon: const Icon(Icons.arrow_forward_ios_rounded),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l10n.thumnNavigationLabel(fromAyah.thumn),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              IconButton.filledTonal(
                iconSize: 22,
                tooltip: l10n.thumnNextTooltip,
                onPressed: widget.enabled && fromAyah.thumn < 480
                    ? () => _selectThumn(fromAyah.thumn + 1)
                    : null,
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
              ),
            ],
          ),
        ],

        const SizedBox(height: 8),

        // Fast Preset Range Extenders (>= 48dp)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            ActionChip(
              avatar: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                l10n.actionAddOneThumn,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: widget.enabled ? _addThumn : null,
            ),
            ActionChip(
              avatar: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                l10n.actionAddTwoThumns,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: widget.enabled ? _addTwoThumns : null,
            ),
            ActionChip(
              avatar: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.actionAddFiveAyahs),
              onPressed: widget.enabled ? () => _addAyahs(5) : null,
            ),
            ActionChip(
              avatar: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.actionAddTenAyahs),
              onPressed: widget.enabled ? () => _addAyahs(10) : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final bool isDark;

  const _Badge({
    required this.icon,
    required this.text,
    required this.color,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
