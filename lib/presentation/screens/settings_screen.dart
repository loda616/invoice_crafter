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
        return Scaffold(
          appBar: AppBar(
            title: const Text('الإعدادات'),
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
              'المظهر',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.brightness_6),
              title: const Text('السمة'),
              subtitle: Text(_getThemeName(settings.themeMode)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showThemeDialog(settings),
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
                  'تفاصيل الشركة',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _saveCompanyInfo,
                  child: const Text('حفظ'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companyNameController,
              decoration: const InputDecoration(
                labelText: 'الاسم',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companyAddressController,
              decoration: const InputDecoration(
                labelText: 'العنوان',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _companyPhoneController,
                    decoration: const InputDecoration(
                      labelText: 'الهاتف',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _companyEmailController,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companyTaxIdController,
              decoration: const InputDecoration(
                labelText: "معرف الضريبة (اختياري)",
                border: OutlineInputBorder(),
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
              title: const Text('لون العلامة التجارية'),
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
              'حول',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const ListTile(
              leading: Icon(Icons.info),
              title: Text('الإصدار'),
              subtitle: Text('1.0.0'),
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: const Text('المساعدة والدعم'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Show help
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: const Text('سياسة الخصوصية'),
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
        return 'وضع النظام';
      case ThemeMode.light:
        return 'الوضع الفاتح';
      case ThemeMode.dark:
        return 'الوضع الداكن';
    }
  }

  void _showThemeDialog(SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر السمة'),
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


  void _pickBrandColor() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر لون العلامة التجارية'),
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
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('تحديد'),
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
      const SnackBar(
        content: Text('تم حفظ معلومات الشركة'),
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