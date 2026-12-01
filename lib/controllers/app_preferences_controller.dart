import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and notifies changes to app locale (en/hi/mr) and Sunlight/Dark theme.
class AppPreferencesController extends ChangeNotifier {
  static const String _languageKey = 'sugarcane_preferred_language_v1';
  static const String _languageChosenKey = 'sugarcane_language_chosen_v1';
  static const String _themeModeKey = 'sugarcane_theme_mode_v1';

  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.dark;
  bool _hasSelectedLanguage = false;
  bool _loaded = false;

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  ThemeMode get themeMode => _themeMode;
  bool get isSunlightMode => _themeMode == ThemeMode.light;
  bool get hasSelectedLanguage => _hasSelectedLanguage;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString(_languageKey);
    final chosen = prefs.getBool(_languageChosenKey) ?? false;
    final savedTheme = prefs.getString(_themeModeKey);

    if (savedLang != null && ['en', 'hi', 'mr'].contains(savedLang)) {
      _locale = Locale(savedLang);
    }
    _hasSelectedLanguage = chosen;
    _themeMode = savedTheme == 'light' ? ThemeMode.light : ThemeMode.dark;
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLanguage(String code, {bool markSelected = true}) async {
    if (!['en', 'hi', 'mr'].contains(code)) return;
    _locale = Locale(code);
    if (markSelected) {
      _hasSelectedLanguage = true;
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code);
    if (markSelected) {
      await prefs.setBool(_languageChosenKey, true);
    }
  }

  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _themeModeKey,
      _themeMode == ThemeMode.light ? 'light' : 'dark',
    );
  }
}
