import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/invoice.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _companyKey = 'company_info';

  ThemeMode _themeMode = ThemeMode.system;
  Company? _defaultCompany;

  ThemeMode get themeMode => _themeMode;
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

      // Load company info
      final companyJson = prefs.getString(_companyKey);
      if (companyJson != null && companyJson.isNotEmpty) {
        try {
          final companyMap = jsonDecode(companyJson) as Map<String, dynamic>;
          _defaultCompany = Company.fromJson(companyMap);
        } catch (e) {
          debugPrint('Error parsing company data: $e');
          _defaultCompany = null;
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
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

  Future<void> setDefaultCompany(Company company) async {
    _defaultCompany = company;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final companyJson = jsonEncode(company.toJson());
      await prefs.setString(_companyKey, companyJson);
    } catch (e) {
      debugPrint('Error saving company info: $e');
    }
  }

  // Helper method to get company info or create default
  Company getCompanyForInvoice() {
    return _defaultCompany ?? Company(
      name: 'اسم الشركة',
      address: 'عنوان الشركة',
      phone: 'رقم الهاتف',
      email: 'البريد الإلكتروني',
      brandColor: Colors.blue,
    );
  }
}
