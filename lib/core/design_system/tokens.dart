import 'package:flutter/material.dart';

/// Central design tokens for the «إِتْقَان» Quran school tracker application.
/// Provides colors, typography, spacing, radii, motion durations, and touch targets.
abstract final class AppColors {
  // Brand Emerald Family
  static const Color primary = Color(0xFF1B5E20);
  static const Color primaryDark = Color(0xFF0D3311);
  static const Color primaryLight = Color(0xFF4CAF50);
  static const Color secondary = Color(0xFF2E7D32);
  static const Color tertiary = Color(0xFF388E3C);

  // Deep Emerald for Topbars and prominent banners
  static const Color headerEmerald = Color(0xFF0D3311);
  static const Color headerEmeraldLight = Color(0xFF144D1A);

  // Sacred Gold Accent (Used strictly for highlights: ممتاز, streaks, progress rings)
  static const Color gold = Color(0xFFC8973E);
  static const Color goldLight = Color(0xFFF9F3E5);
  static const Color goldDark = Color(0xFF9E7226);

  // Light Mode Surfaces (Warm Sand / Ivory)
  static const Color surfaceWarm = Color(0xFFFAF8F5);
  static const Color surfaceCardLight = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF5F2EC);
  static const Color outlineLight = Color(0xFFE2DDD5);
  static const Color textPrimaryLight = Color(0xFF1E2420);
  static const Color textSecondaryLight = Color(0xFF5A645D);
  static const Color textMutedLight = Color(0xFF86928A);

  // Dark Mode Surfaces (Deep Green-Black tones, never pure black)
  static const Color surfaceDark = Color(0xFF0E1712);
  static const Color surfaceCardDark = Color(0xFF14221A);
  static const Color surfaceContainerDark = Color(0xFF192B21);
  static const Color surfaceContainerHighDark = Color(0xFF20352A);
  static const Color surfaceContainerHighestDark = Color(0xFF273E31);
  static const Color backgroundDark = Color(0xFF0A110D);
  static const Color outlineDark = Color(0xFF26392F);
  static const Color textPrimaryDark = Color(0xFFF1F5F2);
  static const Color textSecondaryDark = Color(0xFFC2CDC5);
  static const Color textMutedDark = Color(0xFF94A399);

  // Semantic Attendance Colors (Paired with icons in UI)
  static const Color present = Color(0xFF2E7D32);
  static const Color presentLight = Color(0xFFE8F5E9);
  static const Color presentDarkContainer = Color(0xFF13381B);

  static const Color absent = Color(0xFFC62828);
  static const Color absentLight = Color(0xFFFFEBEE);
  static const Color absentDarkContainer = Color(0xFF3E1212);

  static const Color late = Color(0xFFD97706);
  static const Color lateLight = Color(0xFFFEF3C7);
  static const Color lateDarkContainer = Color(0xFF3E260A);

  static const Color excused = Color(0xFF026AA7);
  static const Color excusedLight = Color(0xFFE0F2FE);
  static const Color excusedDarkContainer = Color(0xFF0C2B3F);

  // 5-Step Evaluation Grades
  static const Color gradeExcellent = Color(0xFFC8973E);
  static const Color gradeVeryGood = Color(0xFF00796B);
  static const Color gradeGood = Color(0xFF1565C0);
  static const Color gradeAcceptable = Color(0xFFD97706);
  static const Color gradeWeak = Color(0xFFC62828);

  // Alert & Feedback Tones
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFC62828);
  static const Color info = Color(0xFF0284C7);
}

/// Standard spacing scale (4, 8, 12, 16, 24, 32, 48)
abstract final class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;
}

/// Standard border radii scale (8, 12, 16, 20, 24, pill)
abstract final class AppRadii {
  static const double rXs = 4.0;
  static const double rSm = 8.0;
  static const double rMd = 12.0;
  static const double rLg = 16.0;
  static const double rXl = 20.0;
  static const double rXxl = 24.0;

  static const BorderRadius xs = BorderRadius.all(Radius.circular(rXs));
  static const BorderRadius sm = BorderRadius.all(Radius.circular(rSm));
  static const BorderRadius md = BorderRadius.all(Radius.circular(rMd));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(rLg));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(rXl));
  static const BorderRadius xxl = BorderRadius.all(Radius.circular(rXxl));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999.0));
}

/// Fast and subtle motion durations (150ms - 250ms)
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 250);
}

/// Touch target sizes strictly adhering to mobile ergonomics
abstract final class AppTouchTargets {
  static const double minTarget = 48.0;
  static const double primaryTarget = 56.0;
}

/// Typography scale with comfortable Arabic line-heights (>= 1.5 for body)
abstract final class AppTypography {
  static const String fontFamily = 'Tajawal';
  static const String fontFamilyMaghribi = 'BouazziMaghribi';

  /// Maghrebi Mabsut calligraphy style (الخط المغربي المبسوط)
  static const TextStyle maghribiDisplay = TextStyle(
    fontFamily: fontFamilyMaghribi,
    fontSize: 28.0,
    fontWeight: FontWeight.normal,
    height: 1.45,
  );

  static const TextStyle maghribiTitle = TextStyle(
    fontFamily: fontFamilyMaghribi,
    fontSize: 22.0,
    fontWeight: FontWeight.normal,
    height: 1.45,
  );

  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32.0,
    fontWeight: FontWeight.bold,
    height: 1.3,
    letterSpacing: -0.5,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26.0,
    fontWeight: FontWeight.bold,
    height: 1.35,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22.0,
    fontWeight: FontWeight.bold,
    height: 1.4,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
    height: 1.4,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    height: 1.45,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    height: 1.45,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15.0,
    fontWeight: FontWeight.normal,
    height: 1.55,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13.5,
    fontWeight: FontWeight.normal,
    height: 1.55,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.0,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const TextStyle statNumberLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30.0,
    fontWeight: FontWeight.w800,
    height: 1.15,
  );

  static const TextStyle statNumberMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22.0,
    fontWeight: FontWeight.w800,
    height: 1.2,
  );
}
