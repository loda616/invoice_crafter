import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../core/localization/app_localizations.dart';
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
    final localizations = AppLocalizations.of(context);
    if (localizations == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(localizations.translate('settings') ?? 'Settings'),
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
        );
      },
    );
  }

  Widget _buildAppearanceSection(SettingsProvider settings) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.translate('appearance') ?? 'Appearance',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.brightness_6),
              title: Text(AppLocalizations.of(context)!.translate('theme') ?? 'Theme'),
              subtitle: Text(_getThemeName(settings.themeMode)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showThemeDialog(settings),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(AppLocalizations.of(context)!.translate('language') ?? 'Language'),
              subtitle: Text(AppLocalizations.of(context)!.translate(settings.locale.languageCode) ?? settings.locale.languageCode),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showLanguageDialog(settings),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanySection(SettingsProvider settings) {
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
                  AppLocalizations.of(context)!.translate('company_details') ?? 'Company Details',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _saveCompanyInfo,
                  child: Text(AppLocalizations.of(context)!.translate('save') ?? 'Save'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companyNameController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.translate('name') ?? 'Name',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companyAddressController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.translate('address') ?? 'Address',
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
                      labelText: AppLocalizations.of(context)!.translate('phone') ?? 'Phone',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _companyEmailController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.translate('email') ?? 'Email',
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
                labelText: "${AppLocalizations.of(context)!.translate('tax') ?? 'Tax'} ID (${AppLocalizations.of(context)!.translate('optional') ?? 'optional'})",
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
              title: Text(AppLocalizations.of(context)!.translate('brand_color') ?? 'Brand Color'),
              subtitle: Text('#${_brandColor.value.toRadixString(16).substring(2).toUpperCase()}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: _pickBrandColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection(SettingsProvider settings) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.translate('about') ?? 'About',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.info),
              title: Text(AppLocalizations.of(context)!.translate('version') ?? 'Version'),
              subtitle: const Text('1.0.0'),
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: Text(AppLocalizations.of(context)!.translate('help_support') ?? 'Help & Support'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Show help
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: Text(AppLocalizations.of(context)!.translate('privacy_policy') ?? 'Privacy Policy'),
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

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return AppLocalizations.of(context)!.translate('system_mode') ?? 'System Mode';
      case ThemeMode.light:
        return AppLocalizations.of(context)!.translate('light_mode') ?? 'Light Mode';
      case ThemeMode.dark:
        return AppLocalizations.of(context)!.translate('dark_mode') ?? 'Dark Mode';
    }
  }

  void _showThemeDialog(SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.translate('choose_theme') ?? 'Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeMode.values.map((mode) {
            return RadioListTile<ThemeMode>(
              title: Text(_getThemeName(mode)),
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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.translate('choose_language') ?? 'Choose Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text(AppLocalizations.of(context)!.translate('english') ?? 'English'),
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
              title: Text(AppLocalizations.of(context)!.translate('arabic') ?? 'Arabic'),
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

  void _pickBrandColor() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.translate('pick_brand_color') ?? 'Pick Brand Color'),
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
            child: Text(AppLocalizations.of(context)!.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.translate('select') ?? 'Select'),
          ),
        ],
      ),
    );
  }

  void _saveCompanyInfo() {
    final settings = context.read<SettingsProvider>();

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
        content: Text(AppLocalizations.of(context)!.translate('company_info_saved') ?? 'Company info saved'),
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