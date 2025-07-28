// presentation/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../providers/settings_provider.dart';
import '../../data/models/invoice.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _companyNameController = TextEditingController();
  final _companyAddressController = TextEditingController();
  final _companyPhoneController = TextEditingController();
  final _companyEmailController = TextEditingController();
  final _companyTaxIdController = TextEditingController();
  Color _brandColor = Colors.blue;

  @override
  void initState() {
    super.initState();
    _loadCompanyInfo();
  }

  void _loadCompanyInfo() {
    final settings = context.read<SettingsProvider>();
    final company = settings.defaultCompany;

    if (company != null) {
      _companyNameController.text = company.name;
      _companyAddressController.text = company.address;
      _companyPhoneController.text = company.phone;
      _companyEmailController.text = company.email;
      _companyTaxIdController.text = company.taxId ?? '';
      _brandColor = company.brandColor ?? Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return Directionality(
          textDirection: settings.locale.languageCode == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Scaffold(
            appBar: AppBar(
              title: Text(settings.locale.languageCode == 'ar' ? 'الإعدادات' : 'Settings'),
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  _buildAppearanceSection(settings),
                  _buildCompanySection(settings),
                  _buildAboutSection(settings),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppearanceSection(SettingsProvider settings) {
    final isArabic = settings.locale.languageCode == 'ar';

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? 'المظهر' : 'Appearance',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.brightness_6),
              title: Text(isArabic ? 'المظهر' : 'Theme'),
              subtitle: Text(_getThemeName(settings.themeMode, isArabic)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showThemeDialog(settings),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(isArabic ? 'اللغة' : 'Language'),
              subtitle: Text(settings.locale.languageCode == 'ar' ? 'العربية' : 'English'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showLanguageDialog(settings),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanySection(SettingsProvider settings) {
    final isArabic = settings.locale.languageCode == 'ar';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isArabic ? 'معلومات الشركة' : 'Company Information',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _saveCompanyInfo,
                  child: Text(isArabic ? 'حفظ' : 'Save'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companyNameController,
              decoration: InputDecoration(
                labelText: isArabic ? 'اسم الشركة' : 'Company Name',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companyAddressController,
              decoration: InputDecoration(
                labelText: isArabic ? 'العنوان' : 'Address',
                border: const OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _companyPhoneController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'رقم الهاتف' : 'Phone',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _companyEmailController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'البريد الإلكتروني' : 'Email',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companyTaxIdController,
              decoration: InputDecoration(
                labelText: isArabic ? 'الرقم الضريبي (اختياري)' : 'Tax ID (Optional)',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _brandColor,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              title: Text(isArabic ? 'لون العلامة التجارية' : 'Brand Color'),
              subtitle: Text('#${_brandColor.value.toRadixString(16).substring(2).toUpperCase()}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _pickBrandColor(isArabic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection(SettingsProvider settings) {
    final isArabic = settings.locale.languageCode == 'ar';

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? 'حول التطبيق' : 'About',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.info),
              title: Text(isArabic ? 'الإصدار' : 'Version'),
              subtitle: const Text('1.0.0'),
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: Text(isArabic ? 'المساعدة والدعم' : 'Help & Support'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Show help
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: Text(isArabic ? 'سياسة الخصوصية' : 'Privacy Policy'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Show privacy policy
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getThemeName(ThemeMode mode, bool isArabic) {
    switch (mode) {
      case ThemeMode.system:
        return isArabic ? 'افتراضي النظام' : 'System Default';
      case ThemeMode.light:
        return isArabic ? 'فاتح' : 'Light';
      case ThemeMode.dark:
        return isArabic ? 'داكن' : 'Dark';
    }
  }

  void _showThemeDialog(SettingsProvider settings) {
    final isArabic = settings.locale.languageCode == 'ar';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArabic ? 'اختر المظهر' : 'Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeMode.values.map((mode) {
            return RadioListTile<ThemeMode>(
              title: Text(_getThemeName(mode, isArabic)),
              value: mode,
              groupValue: settings.themeMode,
              onChanged: (value) {
                if (value != null) {
                  settings.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showLanguageDialog(SettingsProvider settings) {
    final isArabic = settings.locale.languageCode == 'ar';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArabic ? 'اختر اللغة' : 'Choose Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: settings.locale.languageCode,
              onChanged: (value) {
                if (value != null) {
                  settings.setLocale(Locale(value));
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('العربية'),
              value: 'ar',
              groupValue: settings.locale.languageCode,
              onChanged: (value) {
                if (value != null) {
                  settings.setLocale(Locale(value));
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _pickBrandColor(bool isArabic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArabic ? 'اختر لون العلامة التجارية' : 'Pick Brand Color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: _brandColor,
            onColorChanged: (color) {
              setState(() {
                _brandColor = color;
              });
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isArabic ? 'اختيار' : 'Select'),
          ),
        ],
      ),
    );
  }

  void _saveCompanyInfo() {
    final settings = context.read<SettingsProvider>();
    final isArabic = settings.locale.languageCode == 'ar';

    final company = Company(
      name: _companyNameController.text.trim(),
      address: _companyAddressController.text.trim(),
      phone: _companyPhoneController.text.trim(),
      email: _companyEmailController.text.trim(),
      taxId: _companyTaxIdController.text.trim().isNotEmpty
          ? _companyTaxIdController.text.trim()
          : null,
      brandColor: _brandColor,
    );

    settings.setDefaultCompany(company);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isArabic ? 'تم حفظ معلومات الشركة' : 'Company information saved'),
      ),
    );
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _companyAddressController.dispose();
    _companyPhoneController.dispose();
    _companyEmailController.dispose();
    _companyTaxIdController.dispose();
    super.dispose();
  }
}