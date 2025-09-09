import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:slang_flutter/slang_flutter.dart';
import 'app.dart';
import 'gen/strings.g.dart';
import 'presentation/providers/invoice_provider.dart';
import 'presentation/providers/settings_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LocaleSettings.useDeviceLocale();

  runApp(
    TranslationProvider(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
          ChangeNotifierProvider(create: (_) => InvoiceProvider()),
        ],
        child: const InvoiceCraftApp(),
      ),
    ),
  );
}