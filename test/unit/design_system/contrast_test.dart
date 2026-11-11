import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/tokens.dart';

double calculateContrastRatio(Color c1, Color c2) {
  final l1 = c1.computeLuminance();
  final l2 = c2.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Accessibility WCAG AA Contrast Ratios (>= 4.5:1)', () {
    test('Primary text on light background meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(
        AppColors.textPrimaryLight,
        AppColors.surfaceWarm,
      );
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });

    test('Primary text on dark background meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(
        AppColors.textPrimaryDark,
        AppColors.surfaceDark,
      );
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });

    test('White text on primary brand emerald meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(Colors.white, AppColors.primary);
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });

    test('White text on header emerald meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(
        Colors.white,
        AppColors.headerEmerald,
      );
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });

    test('Present text on light present container meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(
        AppColors.present,
        AppColors.presentLight,
      );
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });

    test('Absent text on light absent container meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(
        AppColors.absent,
        AppColors.absentLight,
      );
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });

    test('Excused text on light excused container meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(
        AppColors.excused,
        AppColors.excusedLight,
      );
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });

    test('Danger text on white meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(AppColors.danger, Colors.white);
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });

    test('Primary text on dark card surface meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(
        AppColors.textPrimaryDark,
        AppColors.surfaceCardDark,
      );
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });

    test('Secondary text on dark card surface meets >= 4.5:1', () {
      final ratio = calculateContrastRatio(
        AppColors.textSecondaryDark,
        AppColors.surfaceCardDark,
      );
      expect(ratio, greaterThanOrEqualTo(4.5), reason: 'Ratio was $ratio');
    });
  });
}
