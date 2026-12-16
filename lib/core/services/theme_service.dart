import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/color_themes.dart';

class ThemeService extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _colorKey = 'color_theme';
  static const String _unlockedKey = 'unlocked_color_themes';
  final SharedPreferences _prefs;

  ThemeService(this._prefs);

  ThemeMode get themeMode {
    final value = _prefs.getString(_themeKey) ?? 'light';
    return ThemeMode.values.firstWhere(
      (mode) => mode.toString() == 'ThemeMode.$value',
      orElse: () => ThemeMode.light,
    );
  }

  bool get isDarkMode => themeMode == ThemeMode.dark;

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.toString().split('.').last);
    notifyListeners();
  }

  void toggleTheme() {
    setThemeMode(isDarkMode ? ThemeMode.light : ThemeMode.dark);
  }

  /// Seçili renk teması; açılmamış bir kayıt varsa ücretsiz temaya döner.
  ColorThemeOption get colorTheme {
    final saved = ColorThemes.byId(_prefs.getString(_colorKey));
    return saved != null && isUnlocked(saved) ? saved : ColorThemes.free;
  }

  bool isUnlocked(ColorThemeOption option) =>
      option == ColorThemes.free ||
      (_prefs.getStringList(_unlockedKey) ?? const []).contains(option.id);

  /// Kalbin teklif edeceği sıradaki tema; hepsi açıksa `null`.
  ColorThemeOption? get nextLockedColorTheme {
    for (final option in ColorThemes.all) {
      if (!isUnlocked(option)) return option;
    }
    return null;
  }

  /// Açık bir temayı seçer; kilitli tema yok sayılır.
  Future<void> selectColorTheme(ColorThemeOption option) async {
    if (!isUnlocked(option)) return;
    await _prefs.setString(_colorKey, option.id);
    notifyListeners();
  }

  /// Reklam ödülü: temayı kalıcı olarak açar ve uygular.
  Future<void> unlockColorTheme(ColorThemeOption option) async {
    final unlocked = _prefs.getStringList(_unlockedKey) ?? const <String>[];
    if (!unlocked.contains(option.id)) {
      await _prefs.setStringList(_unlockedKey, [...unlocked, option.id]);
    }
    await selectColorTheme(option);
  }
}
