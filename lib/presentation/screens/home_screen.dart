import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import 'invoice_list_screen.dart';
import 'invoice_editor_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _mobileScreens = [
    const InvoiceListScreen(),
    const InvoiceEditorScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final isArabic = settings.locale.languageCode == 'ar';

        return ResponsiveBuilder(
          builder: (context, sizingInformation) {
            if (sizingInformation.deviceScreenType == DeviceScreenType.desktop) {
              return _buildDesktopLayout(isArabic);
            } else {
              return _buildMobileLayout(isArabic);
            }
          },
        );
      },
    );
  }

  Widget _buildDesktopLayout(bool isArabic) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) => setState(() => _selectedIndex = index),
            labelType: NavigationRailLabelType.all,
            destinations: [
              NavigationRailDestination(
                icon: const Icon(Icons.list_alt),
                label: Text(isArabic ? 'الفواتير' : 'Invoices'),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.add_box),
                label: Text(isArabic ? 'فاتورة جديدة' : 'New Invoice'),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.settings),
                label: Text(isArabic ? 'الإعدادات' : 'Settings'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: _mobileScreens[_selectedIndex],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(bool isArabic) {
    return Scaffold(
      body: _mobileScreens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt),
            label: isArabic ? 'الفواتير' : 'Invoices',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.add_box),
            label: isArabic ? 'جديد' : 'New',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: isArabic ? 'الإعدادات' : 'Settings',
          ),
        ],
      ),
    );
  }
}