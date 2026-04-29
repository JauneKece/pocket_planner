import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  static const String _themeModeKey = 'theme_mode';
  final SharedPreferences _prefs;

  ThemeCubit(this._prefs) : super(_getInitialTheme(_prefs)) {
    // Don't call async method in constructor - it's unsafe
    // Theme is already initialized with _getInitialTheme
  }

  /// Get theme mode immediately for initialization (non-async)
  static ThemeState _getInitialTheme(SharedPreferences prefs) {
    try {
      final savedMode = prefs.getString(_themeModeKey) ?? 'system';
      final themeMode = _stringToThemeModeStatic(savedMode);
      return ThemeLoaded(themeMode);
    } catch (e) {
      return ThemeLoaded(ThemeMode.system);
    }
  }

  /// Load saved theme mode from SharedPreferences
  Future<void> _loadThemeMode() async {
    try {
      final savedMode = _prefs.getString(_themeModeKey) ?? 'system';
      final themeMode = _stringToThemeMode(savedMode);
      emit(ThemeLoaded(themeMode));
    } catch (e) {
      emit(ThemeLoaded(ThemeMode.system));
    }
  }

  /// Set theme mode (light, dark, system)
  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeModeKey, _themeModeToString(mode));
    emit(ThemeLoaded(mode));
  }

  /// Toggle between light and dark mode
  Future<void> toggleTheme() async {
    if (state is ThemeLoaded) {
      final currentMode = (state as ThemeLoaded).themeMode;
      final newMode = currentMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
      await setThemeMode(newMode);
    }
  }

  /// Convert ThemeMode to string for storage
  static String _themeModeToString(ThemeMode mode) {
    return mode.toString().split('.').last;
  }

  /// Convert string to ThemeMode
  static ThemeMode _stringToThemeMode(String value) {
    return ThemeMode.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => ThemeMode.system,
    );
  }

  /// Static helper for immediate theme conversion (no initialization needed)
  static ThemeMode _stringToThemeModeStatic(String value) {
    return ThemeMode.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => ThemeMode.system,
    );
  }
}
