import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/date_period_helper.dart';
import 'package:itqan/features/students/domain/models/student_quality_model.dart';
import 'package:itqan/l10n/app_localizations.dart';

class StudentQualityChart extends StatefulWidget {
  final List<WeekQualityPoint> weeks;

  const StudentQualityChart({super.key, required this.weeks});

  @override
  State<StudentQualityChart> createState() => _StudentQualityChartState();
}

class _StudentQualityChartState extends State<StudentQualityChart> {
  int? _selectedWeekIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    if (widget.weeks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.insufficientQualityData,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      );
    }

    final selectedPoint =
        _selectedWeekIndex != null &&
            _selectedWeekIndex! >= 0 &&
            _selectedWeekIndex! < widget.weeks.length
        ? widget.weeks[_selectedWeekIndex!]
        : widget.weeks.last;

    final selectedHasData =
        selectedPoint.hasData && selectedPoint.recitationsCount > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title & Active Inspection Card
        Card(
          elevation: 0,
          color: AppTheme.primaryGreen.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: AppTheme.primaryGreen.withValues(alpha: 0.15),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.chartWeekHeader(
                        selectedPoint.weekNumber,
                        DatePeriodHelper.formatDateRange(
                          selectedPoint.startDate,
                          selectedPoint.endDate,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreenDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selectedHasData
                          ? l10n.chartPointStats(
                              selectedPoint.recitationsCount,
                              selectedPoint.mistakesCount,
                              selectedPoint.hesitationsCount,
                            )
                          : l10n.noRecitationsThisWeek,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: selectedHasData
                        ? _getColorForScore(selectedPoint.avgScore)
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    selectedHasData && selectedPoint.avgScore > 0
                        ? '${selectedPoint.avgScore}'
                        : '—',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Chart Area
        SizedBox(
          height: 180,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (details) {
                  final x = details.localPosition.dx;
                  final step =
                      constraints.maxWidth /
                      (widget.weeks.length - 1).clamp(1, 99);
                  final idx = (x / step).round().clamp(
                    0,
                    widget.weeks.length - 1,
                  );
                  setState(() {
                    _selectedWeekIndex = idx;
                  });
                },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, 180),
                  painter: _QualityChartPainter(
                    weeks: widget.weeks,
                    selectedIndex:
                        _selectedWeekIndex ?? (widget.weeks.length - 1),
                    isDark: isDark,
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 8),

        // Week Number Indicators (X Axis)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(widget.weeks.length, (idx) {
              final pt = widget.weeks[idx];
              final isSelected =
                  (_selectedWeekIndex ?? (widget.weeks.length - 1)) == idx;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => setState(() => _selectedWeekIndex = idx),
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: AppTouchTargets.minTarget,
                      minHeight: AppTouchTargets.minTarget,
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primaryGreen
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${pt.weekNumber}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                  ? theme.colorScheme.onSurfaceVariant
                                  : Colors.grey.shade600),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Color _getColorForScore(double score) {
    if (score >= 85) return AppTheme.primaryGreen;
    if (score >= 60) return Colors.amber.shade700;
    if (score > 0) return Colors.red.shade700;
    return Colors.grey.shade500;
  }
}

class _QualityChartPainter extends CustomPainter {
  final List<WeekQualityPoint> weeks;
  final int selectedIndex;
  final bool isDark;

  _QualityChartPainter({
    required this.weeks,
    required this.selectedIndex,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (weeks.isEmpty) return;

    const bottomPadding = 20.0;
    final chartHeight = size.height - bottomPadding;
    final width = size.width;
    final stepX = width / (weeks.length - 1).clamp(1, 99);

    final gridPaint = Paint()
      ..color = isDark ? const Color(0xFF2E3830) : Colors.grey.shade200
      ..strokeWidth = 1;

    // Draw horizontal guidelines for scores: 100, 80, 60, 40
    final levels = [100.0, 80.0, 60.0, 40.0];
    for (final lvl in levels) {
      final y = chartHeight - (lvl / 100.0 * chartHeight);
      canvas.drawLine(Offset(0, y), Offset(width, y), gridPaint);
    }

    // Split valid points into contiguous segments (gaps when !hasData or recitationsCount == 0)
    final segments = <List<Offset>>[];
    List<Offset> currentSegment = [];
    final Map<int, Offset> pointPositions = {};

    for (var i = 0; i < weeks.length; i++) {
      final pt = weeks[i];
      final hasData = pt.hasData && pt.recitationsCount > 0;
      final x = i * stepX;

      if (hasData) {
        final score = pt.avgScore.clamp(0.0, 100.0);
        final y = chartHeight - (score / 100.0 * chartHeight);
        final offset = Offset(x, y);
        pointPositions[i] = offset;
        currentSegment.add(offset);
      } else {
        if (currentSegment.isNotEmpty) {
          segments.add(currentSegment);
          currentSegment = [];
        }
      }
    }
    if (currentSegment.isNotEmpty) {
      segments.add(currentSegment);
    }

    // Gradient fill under each contiguous segment (>= 2 points)
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppTheme.primaryGreen.withValues(alpha: 0.25),
          AppTheme.primaryGreen.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, chartHeight));

    for (final seg in segments) {
      if (seg.length >= 2) {
        final path = Path();
        path.moveTo(seg.first.dx, chartHeight);
        path.lineTo(seg.first.dx, seg.first.dy);
        for (var i = 1; i < seg.length; i++) {
          path.lineTo(seg[i].dx, seg[i].dy);
        }
        path.lineTo(seg.last.dx, chartHeight);
        path.close();
        canvas.drawPath(path, fillPaint);
      }
    }

    // Line connecting points in each contiguous segment
    final linePaint = Paint()
      ..color = AppTheme.primaryGreen
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final seg in segments) {
      if (seg.length >= 2) {
        final linePath = Path();
        linePath.moveTo(seg.first.dx, seg.first.dy);
        for (var i = 1; i < seg.length; i++) {
          linePath.lineTo(seg[i].dx, seg[i].dy);
        }
        canvas.drawPath(linePath, linePaint);
      }
    }

    // Dots on points
    for (var i = 0; i < weeks.length; i++) {
      final isSelected = i == selectedIndex;
      final offset = pointPositions[i];

      if (offset != null) {
        final score = weeks[i].avgScore;
        Color dotColor;
        if (score >= 85) {
          dotColor = AppTheme.primaryGreen;
        } else if (score >= 60) {
          dotColor = Colors.amber.shade700;
        } else if (score > 0) {
          dotColor = Colors.red.shade700;
        } else {
          dotColor = Colors.grey.shade400;
        }

        final circlePaint = Paint()..color = dotColor;
        final strokePaint = Paint()
          ..color = isDark ? const Color(0xFF141F18) : Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 3.0 : 1.5;

        final radius = isSelected ? 6.5 : 4.0;
        canvas.drawCircle(offset, radius, circlePaint);
        canvas.drawCircle(offset, radius, strokePaint);
      } else if (isSelected) {
        // Draw subtle placeholder ring at chartHeight for selected gap week
        final x = i * stepX;
        final placeholderPaint = Paint()
          ..color = Colors.grey.shade400
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawCircle(Offset(x, chartHeight), 4.0, placeholderPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QualityChartPainter oldDelegate) {
    return oldDelegate.weeks != weeks ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.isDark != isDark;
  }
}
