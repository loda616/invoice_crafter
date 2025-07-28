import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/invoice.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _localeKey = 'locale';
  static const String _companyKey = 'company_info';

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('en', 'US'); // Default to English with proper country code
  Company? _defaultCompany;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  Company? get defaultCompany => _defaultCompany;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load theme
      final themeIndex = prefs.getInt(_themeKey) ?? 0;
      if (themeIndex < ThemeMode.values.length) {
        _themeMode = ThemeMode.values[themeIndex];
      }

      // Load locale
      final localeCode = prefs.getString(_localeKey) ?? 'en';
      switch (localeCode) {
        case 'ar':
          _locale = const Locale('ar', 'SA');
          break;
        case 'en':
        default:
          _locale = const Locale('en', 'US');
          break;
      }

      // Load company info
      final companyJson = prefs.getString(_companyKey);
      if (companyJson != null) {
        // TODO: Parse company from JSON when needed
        // _defaultCompany = Company.fromJson(jsonDecode(companyJson));
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
      // Keep default values if loading fails
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, mode.index);
    } catch (e) {
      debugPrint('Error saving theme mode: $e');
    }
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, locale.languageCode);
    } catch (e) {
      debugPrint('Error saving locale: $e');
    }
  }

  Future<void> setDefaultCompany(Company company) async {
    _defaultCompany = company;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      // TODO: Implement proper JSON serialization
      await prefs.setString(_companyKey, 'company_json_placeholder');
    } catch (e) {
      debugPrint('Error saving company: $e');
    }
  }
}