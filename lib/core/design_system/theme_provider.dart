import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kThemeModeKey = 'app_theme_mode';
const String _kLastRoleKey = 'app_last_chosen_role';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadSavedTheme();
    return ThemeMode.system;
  }

  Future<void> _loadSavedTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStr = prefs.getString(_kThemeModeKey);
      if (savedStr != null) {
        state = ThemeMode.values.firstWhere(
          (m) => m.name == savedStr,
          orElse: () => ThemeMode.system,
        );
      }
    } catch (e) {
      assert(() {
        debugPrint('ThemeModeNotifier._loadSavedTheme failed: $e');
        return true;
      }());
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kThemeModeKey, mode.name);
    } catch (e) {
      debugPrint('Failed to save themeMode: $e');
    }
  }

  Future<void> toggleTheme() async {
    if (state == ThemeMode.light) {
      await setThemeMode(ThemeMode.dark);
    } else {
      await setThemeMode(ThemeMode.light);
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Helper service for saving and retrieving the last chosen role
abstract final class RolePreferenceService {
  static Future<String?> getLastRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_kLastRoleKey);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveLastRole(String role) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLastRoleKey, role);
    } catch (e) {
      debugPrint('Failed to save lastRole: $e');
    }
  }
}
