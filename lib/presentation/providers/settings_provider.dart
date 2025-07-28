import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/invoice.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _localeKey = 'locale';
  static const String _companyKey = 'company_info';

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('ar'); // Default to Arabic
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
      _themeMode = ThemeMode.values[themeIndex];

      // Load locale
      final localeCode = prefs.getString(_localeKey) ?? 'ar';
      _locale = Locale(localeCode);

      // Load company info
      final companyJson = prefs.getString(_companyKey);
      if (companyJson != null && companyJson.isNotEmpty) {
        try {
          final companyMap = jsonDecode(companyJson) as Map<String, dynamic>;
          _defaultCompany = Company.fromJson(companyMap);
        } catch (e) {
          print('Error parsing company data: $e');
          _defaultCompany = null;
        }
      }

      notifyListeners();
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, mode.index);
    } catch (e) {
      print('Error saving theme mode: $e');
    }
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, locale.languageCode);
    } catch (e) {
      print('Error saving locale: $e');
    }
  }

  Future<void> setDefaultCompany(Company company) async {
    _defaultCompany = company;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final companyJson = jsonEncode(company.toJson());
      await prefs.setString(_companyKey, companyJson);
    } catch (e) {
      print('Error saving company info: $e');
    }
  }

  // Helper method to get company info or create default
  Company getCompanyForInvoice() {
    return _defaultCompany ?? Company(
      name: _locale.languageCode == 'ar' ? 'اسم الشركة' : 'Company Name',
      address: _locale.languageCode == 'ar' ? 'عنوان الشركة' : 'Company Address',
      phone: _locale.languageCode == 'ar' ? 'رقم الهاتف' : 'Phone Number',
      email: _locale.languageCode == 'ar' ? 'البريد الإلكتروني' : 'Email Address',
      brandColor: Colors.blue,
    );
  }
}