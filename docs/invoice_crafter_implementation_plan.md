# Invoice Crafter — Full Implementation Plan
**Branch:** `feature/arabic-only-app`  |  **Total estimated effort:** ~31–41 days  |  **Files to create:** 19  |  **Files to modify:** 18

---

## Phase 1 — Critical Bug Fixes (~2 days)

> These are showstoppers. Fix before anything else. No dependencies between items — can be done in parallel.

---

### CI-1: Global RTL Direction in MaterialApp
**File:** `lib/app.dart`  |  **Effort:** Small

The app has no `locale`, `supportedLocales`, or `Directionality` wrapper. On non-Arabic devices the entire UI renders LTR.

**Current code (lines 20–27):**
```dart
return MaterialApp(
  title: 'فواتير احترافية',
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: settings.themeMode,
  home: const HomeScreen(),
  debugShowCheckedModeBanner: false,
);
```

**Replace with:**
```dart
return MaterialApp(
  title: 'فواتير احترافية',
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: settings.themeMode,
  // Force Arabic locale and RTL
  locale: const Locale('ar'),
  supportedLocales: const [Locale('ar')],
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: const HomeScreen(),
  debugShowCheckedModeBanner: false,
);
```

**Add imports at top of `lib/app.dart`:**
```dart
import 'package:flutter_localizations/flutter_localizations.dart';
```

**Verify:** `flutter_localizations` is already in `pubspec.yaml` (lines 15–16). No dependency change needed.

---

### CI-2: `didChangeDependencies` Resets Invoice Editor
**File:** `lib/presentation/screens/invoice_editor_screen.dart`  |  **Effort:** Small

Every time `didChangeDependencies` fires (keyboard open/close, theme change), the form resets and wipes user input.

**Current code (lines 25–32):**
```dart
@override
void didChangeDependencies() {
  super.didChangeDependencies();
  if (widget.invoice == null) {
    _currentInvoice = _createNewInvoice();
  } else {
    _currentInvoice = widget.invoice!;
  }
}
```

**Replace with:**
```dart
bool _isInitialized = false;

@override
void initState() {
  super.initState();
  // Will initialize in didChangeDependencies on first call only
}

@override
void didChangeDependencies() {
  super.didChangeDependencies();
  if (!_isInitialized) {
    _isInitialized = true;
    if (widget.invoice == null) {
      _currentInvoice = _createNewInvoice();
    } else {
      _currentInvoice = widget.invoice!;
    }
  }
}
```

> Note: We keep `didChangeDependencies` instead of moving to `initState` because `_createNewInvoice()` uses `context.read<SettingsProvider>()`, which isn't safe in `initState`. The guard flag is the correct solution.

---

### CI-3: Save Function Shows Success Without Verifying
**File:** `lib/presentation/screens/invoice_editor_screen.dart`  |  **Effort:** Small

**Current code (lines 190–197):**
```dart
void _saveInvoice() {
  context.read<InvoiceProvider>().saveInvoice(_currentInvoice);
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('تم حفظ الفاتورة بنجاح'),
    ),
  );
}
```

**Replace with:**
```dart
Future<void> _saveInvoice() async {
  final success = await context.read<InvoiceProvider>().saveInvoice(_currentInvoice);
  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(success ? 'تم حفظ الفاتورة بنجاح' : 'فشل في حفظ الفاتورة'),
      backgroundColor: success ? null : Colors.red,
    ),
  );
}
```

Also update `_generatePDF` (line 199):
```dart
Future<void> _generatePDF() async {
  // Show loading indicator
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );

  final success = await context.read<InvoiceProvider>().generatePDF(_currentInvoice);
  if (!mounted) return;

  Navigator.of(context).pop(); // Dismiss loading

  if (!success) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('فشل في إنشاء ملف PDF'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
```

---

### CI-4: Zero Form Validation
**File:** `lib/presentation/widgets/invoice_form.dart`  |  **Effort:** Medium

The form uses raw `TextField` with no validation. Switch to `Form` + `TextFormField`.

**Step 1:** Add form key in `_InvoiceFormState` (after line 21):
```dart
final _formKey = GlobalKey<FormState>();
```

**Step 2:** Wrap the `SingleChildScrollView` in `build()` (line 84) with a `Form`:
```dart
return Form(
  key: _formKey,
  child: SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      // ... existing children
    ),
  ),
);
```

**Step 3:** Convert key `TextField`s to `TextFormField` with validators. Example for company name (line 208):
```dart
TextFormField(
  controller: _companyNameController,
  decoration: const InputDecoration(
    labelText: 'اسم الشركة',
    border: OutlineInputBorder(),
  ),
  validator: (value) {
    if (value == null || value.trim().isEmpty) {
      return 'اسم الشركة مطلوب';
    }
    return null;
  },
),
```

**Step 4:** Add validators for these fields:
| Field | Controller | Validation Rule |
|---|---|---|
| Company name | `_companyNameController` | Required |
| Client name | `_clientNameController` | Required |
| Invoice number | `_invoiceNumberController` | Required |
| Company phone | `_companyPhoneController` | Optional, but if filled must be valid phone |
| Company email | `_companyEmailController` | Optional, but if filled must contain `@` |
| Tax rate | `_taxRateController` | Must be 0–100 |
| Discount | `_discountController` | Must be 0–100 |

**Step 5:** Expose validation method for the parent:
```dart
// Add to InvoiceForm class
bool validate() => _formKey.currentState?.validate() ?? false;
```

**Step 6:** Update `_saveInvoice()` in `invoice_editor_screen.dart` to call validate:
```dart
Future<void> _saveInvoice() async {
  // Add a GlobalKey<InvoiceFormState> or callback mechanism
  if (!_formIsValid) return; // guard
  // ... existing save logic
}
```

> **Approach for parent-child validation:** Add a `GlobalKey<_InvoiceFormState>` to `InvoiceEditorScreen` and call `_formKey.currentState!.validate()` through a method exposed on the form widget.

---

### CI-5: PDF Logo Renders Gray Placeholder
**File:** `lib/data/services/pdf_service.dart`  |  **Effort:** Small

**Current code (lines 75–87):** renders text "الشعار" in a gray box.

**Replace with:**
```dart
if (invoice.company.logo != null) ...[
  // Load logo from file path
  pw.Container(
    width: 100,
    height: 100,
    child: pw.Image(
      pw.MemoryImage(
        File(invoice.company.logo!).readAsBytesSync(),
      ),
      fit: pw.BoxFit.contain,
    ),
  ),
] else ...[
  // Fallback: show company initials
  pw.Container(
    width: 100,
    height: 100,
    decoration: pw.BoxDecoration(
      color: PdfColors.grey200,
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Center(
      child: pw.Text(
        invoice.company.name.isNotEmpty
          ? invoice.company.name.substring(0, 1)
          : '?',
        style: pw.TextStyle(
          font: boldFont,
          fontSize: 40,
          color: PdfColors.grey600,
        ),
      ),
    ),
  ),
],
```

**Add import at top:**
```dart
import 'dart:io';
```

> **Dependency:** This ties into the Business Profile feature (Phase 6) which adds logo selection via `image_picker` (already in pubspec). For now, this makes the logo work if a path is provided.

---

## Phase 2 — Code Quality Fixes (~2–3 days)

> Can be done in parallel. No dependencies on Phase 1.

---

### CQI-1: Database Helper Error Handling
**File:** `lib/data/database/database_helper.dart`  |  **Effort:** Small

The DB helper has zero error handling. Add try/catch to all operations.

**But wait** — looking at the actual code, `DatabaseHelper` only has `database` getter and `_createDB`. The actual CRUD is in `InvoiceRepository` (which uses `SharedPreferences`, not SQLite!). The SQLite tables are created but never used.

**Action items:**
1. Wrap `_initDB` in try/catch:
```dart
Future<Database> _initDB(String filePath) async {
  try {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  } catch (e) {
    debugPrint('Database initialization error: $e');
    rethrow;
  }
}
```

2. Add CRUD methods to `DatabaseHelper` for when we migrate from SharedPreferences (Phase 5):
```dart
Future<int> insert(String table, Map<String, dynamic> data) async {
  try {
    final db = await database;
    return await db.insert(table, data);
  } catch (e) {
    debugPrint('Database insert error: $e');
    rethrow;
  }
}

Future<List<Map<String, dynamic>>> queryAll(String table) async {
  try {
    final db = await database;
    return await db.query(table);
  } catch (e) {
    debugPrint('Database query error: $e');
    return [];
  }
}

Future<int> update(String table, Map<String, dynamic> data, String where, List<dynamic> whereArgs) async {
  try {
    final db = await database;
    return await db.update(table, data, where: where, whereArgs: whereArgs);
  } catch (e) {
    debugPrint('Database update error: $e');
    rethrow;
  }
}

Future<int> delete(String table, String where, List<dynamic> whereArgs) async {
  try {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  } catch (e) {
    debugPrint('Database delete error: $e');
    rethrow;
  }
}
```

---

### CQI-2: Replace Hardcoded Colors
**File:** `lib/presentation/widgets/invoice_preview.dart` and `lib/data/services/pdf_service.dart`  |  **Effort:** Small

**In `invoice_preview.dart`:** Replace direct `Colors.grey[xxx]` references with theme colors:
```
Colors.grey[200]  → Theme.of(context).colorScheme.surfaceVariant
Colors.grey[300]  → Theme.of(context).dividerColor
Colors.grey[600]  → Theme.of(context).textTheme.bodySmall!.color!
Colors.grey[50]   → Theme.of(context).colorScheme.surface
Colors.grey[100]  → Theme.of(context).colorScheme.surfaceContainerHighest
```

**In `pdf_service.dart`:** PDF colors are fine as-is since the PDF doesn't use Flutter's theme system. However, move the header color to a constant:
```dart
// At top of PDFService class
static const _headerColor = PdfColor.fromHex('#1976D2');
```

---

### CQI-3: Replace `print()` with `debugPrint()`
**File:** `lib/presentation/providers/settings_provider.dart`  |  **Effort:** Small

Lines 36, 43, 55, 67 all use `print()`. Replace all with `debugPrint()`:

```dart
// Line 36
debugPrint('Error parsing company data: $e');
// Line 43
debugPrint('Error loading settings: $e');
// Line 55
debugPrint('Error saving theme mode: $e');
// Line 67
debugPrint('Error saving company info: $e');
```

**Add import if not present:**
```dart
import 'package:flutter/foundation.dart'; // for debugPrint
```

> `debugPrint` is already available from `package:flutter/material.dart` which is imported, but explicit is better. Note: `invoice_provider.dart` already uses `debugPrint` — good.

---

### CQI-4: Fix Mixed Arabic/English Strings
**File:** `lib/presentation/widgets/invoice_preview.dart`  |  **Effort:** Small

**Line 259:** `'Tax ID: ${invoice.company.taxId}'`
→ `'الرقم الضريبي: ${invoice.company.taxId}'`

**Line 295:** `'Tax ID: ${invoice.client.taxId}'`
→ `'الرقم الضريبي: ${invoice.client.taxId}'`

Both in `_buildCompanyInfo()` and `_buildClientInfo()`.

**Also in `pdf_service.dart`** — already Arabic (`الرقم الضريبي`) on lines 153 and 176. Good.

---

### CQI-5: Model Serialization Validation
**File:** `lib/data/models/invoice.dart`  |  **Effort:** Small

The `fromJson` factories already have null-coalescing (`??`), but there's no type checking. Add defensive parsing:

```dart
// Add this helper at the top of the file
double _safeDouble(dynamic value, [double fallback = 0]) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

String _safeString(dynamic value, [String fallback = '']) {
  if (value is String) return value;
  return value?.toString() ?? fallback;
}
```

Then use in `InvoiceItem.fromJson`:
```dart
factory InvoiceItem.fromJson(Map<String, dynamic> json) {
  return InvoiceItem(
    description: _safeString(json['description']),
    quantity: _safeDouble(json['quantity'], 0),
    unitPrice: _safeDouble(json['unitPrice'], 0),
    unit: _safeString(json['unit'], 'قطعة'),
  );
}
```

Apply similarly to `Company.fromJson`, `Client.fromJson`, `PaymentTerms.fromJson`.

---

### CQI-6: Clean Unused Imports
**Effort:** Small

Run `dart analyze` and fix. Key known issues:
- `lib/data/models/invoice.dart` line 1: imports `package:flutter/material.dart` but only needs `Color` — can use `import 'dart:ui' show Color;`
- `lib/data/models/invoice_template.dart` line 1: imports `package:flutter/animation.dart show Color` — fine
- Check all files for unused imports after Phase 3 changes

---

### CQI-7: Update `.gitignore`
**File:** `.gitignore`  |  **Effort:** Small

Add these entries:
```gitignore
# Generated files
*.g.dart
*.freezed.dart
*.mocks.dart

# Generated localization
.dart_tool/flutter_gen/

# Platform-specific generated
/android/.gradle/
/android/app/build/
/ios/Pods/
/ios/.symlinks/
/ios/Flutter/Flutter.framework
/ios/Flutter/Flutter.podspec

# Coverage
/coverage/
lcov.info

# IDE
.vscode/
*.swp
*.swo
```

---

### MI-1: No Unit or Widget Tests (CQI-8)
> Deferred to Phase 7. Needs all other code to be stable first.

---

## Phase 3 — Architecture Improvements (~4–5 days)

> Depends on Phase 1 (CI-4 form validation) and Phase 2 being complete.

---

### AI-1: Implement or Remove 5 Empty Widget Files
**Files:** `client_section.dart`, `company_section.dart`, `invoice_details_section.dart`, `items_section.dart`, `invoice_form_controller.dart`  |  **Effort:** Medium

These files exist but are completely empty. The 578-line `invoice_form.dart` contains all the code that should be split into these files.

**Strategy:** Extract sections from `InvoiceForm` into these widgets.

#### `lib/presentation/widgets/invoice_details_section.dart`
Extract `_buildInvoiceDetailsSection()` (lines 160–198 of invoice_form.dart):
```dart
import 'package:flutter/material.dart';
import '../../data/models/invoice.dart';

class InvoiceDetailsSection extends StatelessWidget {
  final TextEditingController invoiceNumberController;
  final DateTime date;
  final ValueChanged<DateTime> onDateChanged;

  const InvoiceDetailsSection({
    super.key,
    required this.invoiceNumberController,
    required this.date,
    required this.onDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: invoiceNumberController,
              decoration: const InputDecoration(
                labelText: 'رقم الفاتورة',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'رقم الفاتورة مطلوب';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('تاريخ الفاتورة'),
              subtitle: Text('${date.day}/${date.month}/${date.year}'),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) onDateChanged(picked);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

#### `lib/presentation/widgets/company_section.dart`
Extract `_buildCompanySection()` (lines 200–250):
```dart
import 'package:flutter/material.dart';

class CompanySection extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController addressController;
  final TextEditingController phoneController;
  final TextEditingController emailController;

  const CompanySection({
    super.key,
    required this.nameController,
    required this.addressController,
    required this.phoneController,
    required this.emailController,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الشركة',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'اسم الشركة مطلوب' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: addressController,
              decoration: const InputDecoration(labelText: 'العنوان', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: 'رقم الهاتف', border: OutlineInputBorder()),
                    keyboardType: TextInputType.phone,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

#### `lib/presentation/widgets/client_section.dart`
Same pattern — extract `_buildClientSection()` (lines 252–301).

#### `lib/presentation/widgets/items_section.dart`
Extract `_buildItemsSection()` and `_buildItemRow()` (lines 304–386). This is the most complex extraction since it manages a list of dynamic controllers.

#### `lib/presentation/widgets/invoice_form_controller.dart`
Create a controller class that holds all the TextEditingControllers and item state:
```dart
import 'package:flutter/material.dart';
import '../../data/models/invoice.dart';

class InvoiceFormController {
  final TextEditingController invoiceNumber;
  final TextEditingController companyName;
  final TextEditingController companyAddress;
  final TextEditingController companyPhone;
  final TextEditingController companyEmail;
  final TextEditingController clientName;
  final TextEditingController clientAddress;
  final TextEditingController clientPhone;
  final TextEditingController clientEmail;
  final TextEditingController notes;
  final TextEditingController taxRate;
  final TextEditingController discount;

  List<InvoiceItem> items;
  List<List<TextEditingController>> itemControllers;

  InvoiceFormController.fromInvoice(Invoice invoice)
      : invoiceNumber = TextEditingController(text: invoice.invoiceNumber),
        companyName = TextEditingController(text: invoice.company.name),
        companyAddress = TextEditingController(text: invoice.company.address),
        companyPhone = TextEditingController(text: invoice.company.phone),
        companyEmail = TextEditingController(text: invoice.company.email),
        clientName = TextEditingController(text: invoice.client.name),
        clientAddress = TextEditingController(text: invoice.client.address),
        clientPhone = TextEditingController(text: invoice.client.phone),
        clientEmail = TextEditingController(text: invoice.client.email),
        notes = TextEditingController(text: invoice.notes),
        taxRate = TextEditingController(text: invoice.taxRate.toString()),
        discount = TextEditingController(text: invoice.discount.toString()),
        items = List.from(invoice.items),
        itemControllers = invoice.items.map((item) => [
          TextEditingController(text: item.description),
          TextEditingController(text: item.quantity.toString()),
          TextEditingController(text: item.unitPrice.toString()),
        ]).toList();

  void dispose() {
    invoiceNumber.dispose();
    companyName.dispose();
    companyAddress.dispose();
    companyPhone.dispose();
    companyEmail.dispose();
    clientName.dispose();
    clientAddress.dispose();
    clientPhone.dispose();
    clientEmail.dispose();
    notes.dispose();
    taxRate.dispose();
    discount.dispose();
    for (final list in itemControllers) {
      for (final c in list) { c.dispose(); }
    }
  }
}
```

**After extraction:** `invoice_form.dart` drops from 578 lines to ~150 lines, composing the sub-widgets.

---

### AI-2: Wire Up Dead Code Widgets
**Files:** `lib/presentation/screens/invoice_list_screen.dart`, `lib/presentation/screens/home_screen.dart`  |  **Effort:** Small

#### Wire `EnhancedInvoiceCard` into `InvoiceListScreen`

**In `invoice_list_screen.dart`**, replace `_buildInvoiceCard` (lines 93–193) with:
```dart
import '../widgets/enhanced_invoice_card.dart';

// In _buildInvoiceList, replace the itemBuilder:
itemBuilder: (context, index) {
  final invoice = invoices[index];
  return EnhancedInvoiceCard(
    invoice: invoice,
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => InvoiceEditorScreen(invoice: invoice),
        ),
      );
    },
    onAction: (action) => _handleInvoiceAction(action, invoice),
  );
},
```

#### Wire `ModernDashboardCards` into `HomeScreen`

**In `home_screen.dart`**, add dashboard above the invoice list:
```dart
import '../widgets/modern_dashboard_cards.dart';
import '../providers/invoice_provider.dart';

// In _buildMobileLayout, update body to show dashboard at top:
body: _selectedIndex == 0
  ? Column(
      children: [
        Consumer<InvoiceProvider>(
          builder: (context, provider, _) {
            return ModernDashboardCards(
              totalRevenue: provider.totalRevenue,
              pendingRevenue: provider.pendingRevenue,
              totalInvoices: provider.invoices.length,
              paidInvoices: provider.filterByStatus(InvoiceStatus.paid).length,
              overdueInvoices: provider.filterByStatus(InvoiceStatus.overdue).length,
            );
          },
        ),
        const Expanded(child: InvoiceListScreen()),
      ],
    )
  : _mobileScreens[_selectedIndex],
```

---

### AI-3: State Management — Split Providers
**Files:** New file `lib/presentation/providers/pdf_provider.dart`  |  **Effort:** Medium

The `InvoiceProvider` handles both data management and PDF generation. Split out PDF:

```dart
// lib/presentation/providers/pdf_provider.dart
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../data/models/invoice.dart';
import '../../data/services/pdf_service.dart';

class PdfProvider extends ChangeNotifier {
  bool _isGenerating = false;
  String? _lastError;

  bool get isGenerating => _isGenerating;
  String? get lastError => _lastError;

  Future<bool> generatePDF(Invoice invoice) async {
    _isGenerating = true;
    _lastError = null;
    notifyListeners();

    try {
      final pdfData = await PDFService.generateInvoicePDF(invoice);
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/invoice_${invoice.invoiceNumber}.pdf');
      await file.writeAsBytes(pdfData);
      await PDFService.shareInvoice(invoice);
      return true;
    } catch (e) {
      _lastError = e.toString();
      debugPrint('Error generating PDF: $e');
      return false;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<bool> printInvoice(Invoice invoice) async {
    try {
      await PDFService.printInvoice(invoice);
      return true;
    } catch (e) {
      _lastError = e.toString();
      debugPrint('Error printing invoice: $e');
      return false;
    }
  }
}
```

**Register in `main.dart`:**
```dart
import 'presentation/providers/pdf_provider.dart';

// Add to MultiProvider:
ChangeNotifierProvider(create: (_) => PdfProvider()),
```

---

### AI-4: Create InvoiceCalculator Utility
**File:** New file `lib/core/utils/invoice_calculator.dart`  |  **Effort:** Small

```dart
import '../../data/models/invoice.dart';

class InvoiceCalculator {
  static double subtotal(List<InvoiceItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.total);
  }

  static double taxAmount(List<InvoiceItem> items, double taxRate) {
    return subtotal(items) * (taxRate / 100);
  }

  static double discountAmount(List<InvoiceItem> items, double discount) {
    return subtotal(items) * (discount / 100);
  }

  static double total(List<InvoiceItem> items, double taxRate, double discount) {
    final sub = subtotal(items);
    return sub + (sub * taxRate / 100) - (sub * discount / 100);
  }

  /// Format number for Arabic display
  static String formatCurrency(double amount, String symbol) {
    return '${amount.toStringAsFixed(2)} $symbol';
  }

  /// Generate next invoice number
  static String generateInvoiceNumber(int existingCount) {
    final now = DateTime.now();
    final seq = (existingCount + 1).toString().padLeft(4, '0');
    return 'INV-${now.year}-$seq';
  }
}
```

---

## Phase 4 — UI/UX Improvements (~5–7 days)

> Depends on Phase 1 (RTL fix) and Phase 3 (widget extraction). Can run in parallel with Phase 2.

---

### UX-1: Replace LTR Arrow Icons in Settings
**File:** `lib/presentation/screens/settings_screen.dart`  |  **Effort:** Small

Lines 83, 176, 208, 216 all use `Icons.arrow_forward_ios` which points the wrong way in RTL.

**Replace all instances:**
```dart
// Before
trailing: const Icon(Icons.arrow_forward_ios, size: 16),
// After
trailing: const Icon(Icons.arrow_back_ios, size: 16),
```

---

### UX-2: Arabic Font for App UI
**File:** `lib/core/themes/app_theme.dart`  |  **Effort:** Small

**Step 1:** Add Cairo font to `pubspec.yaml` assets:
```yaml
fonts:
  - family: Amiri
    fonts:
      - asset: assets/fonts/Amiri-Regular.ttf
      - asset: assets/fonts/Amiri-Bold.ttf
        weight: 700
  - family: Cairo
    fonts:
      - asset: assets/fonts/Cairo-Regular.ttf
      - asset: assets/fonts/Cairo-Bold.ttf
        weight: 700
```

> Download Cairo font files from Google Fonts and place in `assets/fonts/`.

**Step 2:** Set `fontFamily` in both themes:
```dart
// In lightTheme getter, add:
fontFamily: 'Cairo',

// In darkTheme getter, add:
fontFamily: 'Cairo',
```

---

### UX-3: Fix PDF Totals Alignment
**File:** `lib/data/services/pdf_service.dart`  |  **Effort:** Small

**Line 238:** `alignment: pw.Alignment.centerLeft` should be `centerRight` for RTL:
```dart
return pw.Align(
  alignment: pw.Alignment.centerRight, // RTL: totals on the right
  child: pw.Container(
    width: 250,
    // ...
  ),
);
```

---

### UX-4: Empty State Illustration
**File:** `lib/presentation/screens/invoice_list_screen.dart`  |  **Effort:** Small

**Replace lines 76–79:**
```dart
if (invoices.isEmpty) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[300]),
        const SizedBox(height: 16),
        Text(
          'لا توجد فواتير بعد',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.grey[500],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'أنشئ أول فاتورة بالضغط على زر +',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[400],
          ),
        ),
      ],
    ),
  );
}
```

---

### UX-5: Loading Feedback During PDF Generation
Already handled in CI-3 above (`_generatePDF` shows a `CircularProgressIndicator` dialog).

---

### UX-6: Unsaved Changes Confirmation
**File:** `lib/presentation/screens/invoice_editor_screen.dart`  |  **Effort:** Small

Add `WillPopScope` (or `PopScope` for newer Flutter) to the `Scaffold`:

```dart
bool _hasUnsavedChanges = false;

// In _buildMobileLayout and _buildDesktopLayout, wrap Scaffold:
PopScope(
  canPop: !_hasUnsavedChanges,
  onPopInvokedWithResult: (didPop, result) async {
    if (didPop) return;
    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تغييرات غير محفوظة'),
        content: const Text('لديك تغييرات غير محفوظة. هل تريد المغادرة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('البقاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('مغادرة'),
          ),
        ],
      ),
    );
    if (shouldPop == true && context.mounted) {
      Navigator.of(context).pop();
    }
  },
  child: Scaffold(/* existing code */),
)

// Set _hasUnsavedChanges = true in the onInvoiceChanged callback
```

---

### UX-7: Swipe-to-Delete with Undo
**File:** `lib/presentation/screens/invoice_list_screen.dart`  |  **Effort:** Small

Wrap each card in `Dismissible`:
```dart
return Dismissible(
  key: Key(invoice.id),
  direction: DismissDirection.endToStart,
  background: Container(
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.only(left: 20),
    color: Colors.red,
    child: const Icon(Icons.delete, color: Colors.white),
  ),
  confirmDismiss: (_) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الفاتورة'),
        content: const Text('هل أنت متأكد؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف')),
        ],
      ),
    );
  },
  onDismissed: (_) {
    final provider = context.read<InvoiceProvider>();
    provider.deleteInvoice(invoice.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تم حذف الفاتورة'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => provider.saveInvoice(invoice),
        ),
      ),
    );
  },
  child: EnhancedInvoiceCard(/* ... */),
);
```

---

### UX-8: Hijri Date Picker
**Effort:** Medium  |  **New dependency:** `hijri_picker` or `hijri` package

Add to `pubspec.yaml`:
```yaml
hijri: ^3.0.0
```

Create a toggle in the date picker UI that switches between Gregorian and Hijri calendars. This is a larger UI piece — implement as a custom bottom sheet with a tab for each calendar system.

---

### UX-9: Invoice Number Auto-Generation
**File:** `lib/presentation/screens/invoice_editor_screen.dart`  |  **Effort:** Small

Already partially done (line 40). Improve with `InvoiceCalculator.generateInvoiceNumber()`:
```dart
invoiceNumber: InvoiceCalculator.generateInvoiceNumber(
  context.read<InvoiceProvider>().invoices.length,
),
```

---

### UX-10: Dashboard with Real Data
Already handled in AI-2 above.

---

### UX-11: Search & Filter Enhancement
**File:** `lib/presentation/screens/invoice_list_screen.dart`  |  **Effort:** Small

The search bar exists but the filter button (calling `_showFilterMenu`) is never shown in the UI. Add it:

```dart
// In AppBar actions:
appBar: AppBar(
  title: const Text('الفواتير'),
  actions: [
    IconButton(
      icon: const Icon(Icons.filter_list),
      onPressed: _showFilterMenu,
    ),
  ],
),
```

Also add date range filter chips to `_showFilterMenu`.

---

### UX-12: Dark Mode Verification
**File:** `lib/core/themes/app_theme.dart`  |  **Effort:** Small

The dark theme is well-defined. Key issue: `invoice_preview.dart` uses hardcoded white/grey colors that won't adapt. Replace:
- Line 18: `color: Colors.grey[200]` → `color: Theme.of(context).scaffoldBackgroundColor`
- Line 19: `color: Colors.white` → `color: Theme.of(context).cardColor`

---

### UX-13: Keyboard-Friendly Forms
**File:** `lib/presentation/widgets/invoice_form.dart` (and extracted sections)  |  **Effort:** Small

Add `TextInputAction.next` to sequential fields:
```dart
TextFormField(
  controller: _companyNameController,
  textInputAction: TextInputAction.next,
  // ...
),
```

Set `TextInputType` properly:
- Phone fields: `TextInputType.phone`
- Email fields: `TextInputType.emailAddress`
- Number fields: `TextInputType.numberWithOptions(decimal: true)`

---

### UX-14: Responsive Tablet Layout
**File:** `lib/presentation/screens/invoice_list_screen.dart`  |  **Effort:** Medium

Use `LayoutBuilder` to switch to a grid on tablets:
```dart
return LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 600) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.8,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: invoices.length,
        itemBuilder: (context, index) => EnhancedInvoiceCard(/* ... */),
      );
    }
    return ListView.builder(/* existing */);
  },
);
```

---

## Phase 5 — High Priority Features (~8–10 days)

> Depends on Phases 1–3 being complete.

---

### HP-1: Client Management Module
**New files:**
- `lib/data/models/client_model.dart` (reuse existing `Client` class)
- `lib/data/repositories/client_repository.dart`
- `lib/presentation/providers/client_provider.dart`
- `lib/presentation/screens/client_list_screen.dart`
- `lib/presentation/screens/client_editor_screen.dart`

**Effort:** Large

The SQLite `clients` table already exists (database_helper.dart lines 38–47).

#### `lib/data/repositories/client_repository.dart`
```dart
import 'dart:convert';
import '../database/database_helper.dart';
import '../models/invoice.dart';

class ClientRepository {
  final _db = DatabaseHelper.instance;

  Future<List<Client>> getAllClients() async {
    final maps = await _db.queryAll('clients');
    return maps.map((map) => Client(
      id: map['id'] as String,
      name: map['name'] as String,
      address: map['address'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String? ?? '',
      taxId: map['tax_id'] as String?,
    )).toList();
  }

  Future<void> saveClient(Client client) async {
    await _db.insert('clients', {
      'id': client.id,
      'name': client.name,
      'address': client.address,
      'phone': client.phone,
      'email': client.email,
      'tax_id': client.taxId,
    });
  }

  Future<void> updateClient(Client client) async {
    await _db.update('clients', {
      'name': client.name,
      'address': client.address,
      'phone': client.phone,
      'email': client.email,
      'tax_id': client.taxId,
    }, 'id = ?', [client.id]);
  }

  Future<void> deleteClient(String id) async {
    await _db.delete('clients', 'id = ?', [id]);
  }
}
```

#### Add "Clients" tab to navigation
In `home_screen.dart`, add a 4th navigation item:
```dart
BottomNavigationBarItem(
  icon: Icon(Icons.people),
  label: 'العملاء',
),
```

#### Auto-fill client in invoice form
In the client section of the invoice form, add a dropdown/search that queries `ClientProvider` and auto-fills the fields.

---

### HP-2: PDF Template System
**New files:**
- `lib/data/services/pdf_templates/classic_template.dart`
- `lib/data/services/pdf_templates/modern_template.dart`
- `lib/data/services/pdf_templates/minimal_template.dart`
- `lib/data/services/pdf_templates/professional_template.dart`

**Effort:** Large

The `InvoiceTemplate` enum already exists (`lib/data/models/invoice_template.dart`).

**Step 1:** Create an abstract base:
```dart
// lib/data/services/pdf_templates/base_template.dart
import 'package:pdf/widgets.dart' as pw;
import '../../../data/models/invoice.dart';

abstract class PdfTemplateBuilder {
  Future<pw.Document> build(Invoice invoice);
}
```

**Step 2:** Implement each template with different styling. The current `pdf_service.dart` becomes the "modern" template.

**Step 3:** Add template selection to settings/invoice editor:
```dart
// In SettingsProvider, add:
InvoiceTemplate _selectedTemplate = InvoiceTemplate.modern;
InvoiceTemplate get selectedTemplate => _selectedTemplate;

Future<void> setTemplate(InvoiceTemplate template) async {
  _selectedTemplate = template;
  notifyListeners();
  // Persist to SharedPreferences
}
```

---

### HP-3: Invoice Status Workflow
**File:** `lib/data/models/invoice.dart`  |  **Effort:** Medium

The `InvoiceStatus` enum already exists with all needed values. Add `copyWith` to `Invoice`:

```dart
Invoice copyWith({
  String? id,
  String? invoiceNumber,
  DateTime? date,
  Company? company,
  Client? client,
  List<InvoiceItem>? items,
  double? taxRate,
  double? discount,
  PaymentTerms? paymentTerms,
  String? notes,
  String? currency,
  InvoiceStatus? status,
}) {
  return Invoice(
    id: id ?? this.id,
    invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    date: date ?? this.date,
    company: company ?? this.company,
    client: client ?? this.client,
    items: items ?? this.items,
    taxRate: taxRate ?? this.taxRate,
    discount: discount ?? this.discount,
    paymentTerms: paymentTerms ?? this.paymentTerms,
    notes: notes ?? this.notes,
    currency: currency ?? this.currency,
    status: status ?? this.status,
  );
}
```

Add status change method to `InvoiceProvider`:
```dart
Future<bool> updateStatus(String invoiceId, InvoiceStatus newStatus) async {
  final invoice = _invoices.firstWhere((i) => i.id == invoiceId);
  final updated = invoice.copyWith(status: newStatus);
  return saveInvoice(updated);
}
```

Add status badge rendering to `EnhancedInvoiceCard` (already done — just needs to be wired up).

---

### HP-4: ZATCA E-Invoicing QR Code
**New file:** `lib/core/utils/zatca_helper.dart`  |  **Effort:** Medium

**Add dependency:**
```yaml
qr_flutter: ^4.1.0
```

```dart
import 'dart:convert';
import 'dart:typed_data';
import '../../data/models/invoice.dart';

class ZatcaHelper {
  /// Generate ZATCA-compliant TLV (Tag-Length-Value) QR code data
  static Uint8List generateQrData(Invoice invoice) {
    final fields = <int, String>{
      1: invoice.company.name,             // Seller name
      2: invoice.company.taxId ?? '',      // VAT registration number
      3: invoice.date.toIso8601String(),   // Timestamp
      4: invoice.total.toStringAsFixed(2), // Invoice total with VAT
      5: invoice.taxAmount.toStringAsFixed(2), // VAT amount
    };

    final bytes = <int>[];
    fields.forEach((tag, value) {
      final valueBytes = utf8.encode(value);
      bytes.add(tag);
      bytes.add(valueBytes.length);
      bytes.addAll(valueBytes);
    });

    return Uint8List.fromList(bytes);
  }

  /// Get base64-encoded QR data for embedding in PDF
  static String generateQrBase64(Invoice invoice) {
    return base64Encode(generateQrData(invoice));
  }
}
```

**Add QR to PDF footer** in `pdf_service.dart`:
```dart
// In _buildFooter, add before the thank-you message:
if (invoice.company.taxId != null) {
  final qrData = ZatcaHelper.generateQrBase64(invoice);
  // Use pw.BarcodeWidget to render QR
  pw.BarcodeWidget(
    barcode: pw.Barcode.qrCode(),
    data: qrData,
    width: 100,
    height: 100,
  ),
}
```

---

## Phase 6 — Medium Priority Features (~7–10 days)

> Can start in parallel with Phase 5 items that are independent.

---

### MP-1: Recurring Invoices
**New files:**
- `lib/data/models/recurring_invoice.dart`
- `lib/data/repositories/recurring_repository.dart`
- `lib/presentation/screens/recurring_invoices_screen.dart`

**Effort:** Large

```dart
// lib/data/models/recurring_invoice.dart
enum RecurrenceInterval { weekly, biweekly, monthly, quarterly, yearly }

class RecurringInvoice {
  final String id;
  final Invoice template;
  final RecurrenceInterval interval;
  final DateTime nextDueDate;
  final bool isActive;

  // ...constructor, toJson, fromJson
}
```

Add a DB table for recurring invoices and a background check on app launch.

---

### MP-2: Multi-Currency Support
**File:** `lib/data/models/invoice.dart`  |  **Effort:** Small

Already has `currency` field defaulting to `'ر.س'`. Add a currency picker:

```dart
// lib/core/constants/currencies.dart
const currencies = {
  'SAR': 'ر.س',
  'AED': 'د.إ',
  'EGP': 'ج.م',
  'USD': '\$',
  'EUR': '€',
  'GBP': '£',
  'KWD': 'د.ك',
  'QAR': 'ر.ق',
  'BHD': 'د.ب',
  'OMR': 'ر.ع',
};
```

Add a dropdown in the invoice form's additional section.

---

### MP-3: Export to Excel/CSV
**New file:** `lib/data/services/export_service.dart`  |  **Effort:** Medium

```dart
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/invoice.dart';

class ExportService {
  static Future<File> exportToCSV(List<Invoice> invoices) async {
    final buffer = StringBuffer();
    // UTF-8 BOM for Excel Arabic support
    buffer.write('\uFEFF');
    buffer.writeln('رقم الفاتورة,العميل,التاريخ,المجموع الفرعي,الضريبة,الخصم,الإجمالي,الحالة');

    for (final inv in invoices) {
      buffer.writeln(
        '${inv.invoiceNumber},'
        '${inv.client.name},'
        '${inv.date.toIso8601String().split("T")[0]},'
        '${inv.subtotal.toStringAsFixed(2)},'
        '${inv.taxAmount.toStringAsFixed(2)},'
        '${inv.discountAmount.toStringAsFixed(2)},'
        '${inv.total.toStringAsFixed(2)},'
        '${inv.status.name}'
      );
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/invoices_export.csv');
    return file.writeAsString(buffer.toString());
  }
}
```

---

### MP-4: Invoice Sharing
**File:** `lib/data/services/pdf_service.dart`  |  **Effort:** Small

Already has `shareInvoice()` using `Printing.sharePdf()`. Enhance with direct WhatsApp:

```dart
import 'package:url_launcher/url_launcher.dart';

static Future<void> shareViaWhatsApp(Invoice invoice, String phoneNumber) async {
  final pdfData = await generateInvoicePDF(invoice);
  // Save to temp then share
  await Printing.sharePdf(
    bytes: pdfData,
    filename: 'فاتورة_${invoice.invoiceNumber}.pdf',
  );
}
```

Add `url_launcher` to `pubspec.yaml`:
```yaml
url_launcher: ^6.2.5
```

---

### MP-5: Business Profile Setup
**File:** `lib/presentation/screens/settings_screen.dart`  |  **Effort:** Medium

The settings screen already has company fields. Enhance with:

1. **Logo picker** using the existing `image_picker` dependency:
```dart
import 'package:image_picker/image_picker.dart';

Future<void> _pickLogo() async {
  final picker = ImagePicker();
  final image = await picker.pickImage(source: ImageSource.gallery);
  if (image != null) {
    setState(() {
      _logoPath = image.path;
    });
  }
}
```

2. **Bank details fields:**
```dart
TextFormField(
  controller: _bankAccountController,
  decoration: const InputDecoration(
    labelText: 'رقم الحساب البنكي',
    border: OutlineInputBorder(),
  ),
),
TextFormField(
  controller: _ibanController,
  decoration: const InputDecoration(
    labelText: 'رقم الآيبان',
    border: OutlineInputBorder(),
  ),
),
```

3. Save logo path in `Company` model and persist via `SettingsProvider`.

---

## Phase 7 — Testing (~3–4 days)

> Start after Phases 1–4 are stable.

---

### Create test files:
- `test/models/invoice_test.dart`
- `test/models/invoice_calculator_test.dart`
- `test/utils/zatca_helper_test.dart`
- `test/widgets/invoice_form_test.dart`
- `test/providers/invoice_provider_test.dart`

#### Example: `test/models/invoice_test.dart`
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_crafter/data/models/invoice.dart';

void main() {
  group('Invoice', () {
    test('calculates subtotal correctly', () {
      final invoice = Invoice(
        id: '1',
        invoiceNumber: 'INV-001',
        date: DateTime.now(),
        company: Company(name: 'Test', address: '', phone: '', email: ''),
        client: Client(id: '1', name: 'Client', address: '', phone: '', email: ''),
        items: [
          InvoiceItem(description: 'Item 1', quantity: 2, unitPrice: 100),
          InvoiceItem(description: 'Item 2', quantity: 1, unitPrice: 50),
        ],
        paymentTerms: PaymentTerms(dueDays: 30),
        taxRate: 15,
        discount: 10,
      );

      expect(invoice.subtotal, 250.0);
      expect(invoice.taxAmount, 37.5);
      expect(invoice.discountAmount, 25.0);
      expect(invoice.total, 262.5);
    });

    test('serializes and deserializes correctly', () {
      final original = Invoice(
        id: '1',
        invoiceNumber: 'INV-001',
        date: DateTime(2026, 3, 22),
        company: Company(name: 'شركة', address: 'عنوان', phone: '0500000000', email: 'a@b.com'),
        client: Client(id: '1', name: 'عميل', address: 'عنوان', phone: '0500000001', email: 'c@d.com'),
        items: [InvoiceItem(description: 'خدمة', quantity: 1, unitPrice: 500)],
        paymentTerms: PaymentTerms(dueDays: 30),
      );

      final json = original.toJson();
      final restored = Invoice.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.invoiceNumber, original.invoiceNumber);
      expect(restored.total, original.total);
      expect(restored.client.name, original.client.name);
    });
  });

  group('InvoiceItem', () {
    test('handles malformed JSON gracefully', () {
      final item = InvoiceItem.fromJson({
        'description': null,
        'quantity': 'invalid',
        'unitPrice': null,
      });

      expect(item.description, '');
      expect(item.quantity, 0);
      expect(item.unitPrice, 0);
    });
  });
}
```

#### Example: `test/utils/zatca_helper_test.dart`
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_crafter/core/utils/zatca_helper.dart';
import 'package:invoice_crafter/data/models/invoice.dart';

void main() {
  test('generates valid TLV QR data', () {
    final invoice = Invoice(
      id: '1',
      invoiceNumber: 'INV-001',
      date: DateTime(2026, 3, 22),
      company: Company(
        name: 'شركة اختبار',
        address: 'الرياض',
        phone: '0500000000',
        email: 'test@test.com',
        taxId: '300000000000003',
      ),
      client: Client(id: '1', name: 'عميل', address: '', phone: '', email: ''),
      items: [InvoiceItem(description: 'خدمة', quantity: 1, unitPrice: 1000)],
      paymentTerms: PaymentTerms(dueDays: 30),
      taxRate: 15,
    );

    final qrData = ZatcaHelper.generateQrData(invoice);
    expect(qrData.isNotEmpty, true);
    // Tag 1 should be first byte
    expect(qrData[0], 1);
  });
}
```

---

## Dependency Graph

```
Phase 1 (CI fixes) ──→ Phase 3 (Architecture) ──→ Phase 5 (HP Features)
       │                        │                         │
       │                        ↓                         ↓
       │               Phase 4 (UX)              Phase 6 (MP Features)
       │                                                  │
       ↓                                                  ↓
Phase 2 (CQ fixes) ─────────────────────────────→ Phase 7 (Tests)
```

**Parallel work opportunities:**
- Phase 1 items (CI-1 through CI-5) can all be done simultaneously
- Phase 2 items can all be done simultaneously
- Phase 2 can run in parallel with Phase 1
- Phase 4 UX items can mostly run in parallel with each other
- HP-1 (clients), HP-2 (templates), HP-4 (ZATCA) are independent
- MP-2 (currency), MP-3 (export), MP-4 (sharing) are independent

---

## Summary: All Files

### Files to Create (19)
| # | Path | Phase |
|---|---|---|
| 1 | `lib/core/utils/invoice_calculator.dart` | 3 |
| 2 | `lib/core/utils/zatca_helper.dart` | 5 |
| 3 | `lib/core/constants/currencies.dart` | 6 |
| 4 | `lib/presentation/providers/pdf_provider.dart` | 3 |
| 5 | `lib/presentation/providers/client_provider.dart` | 5 |
| 6 | `lib/data/repositories/client_repository.dart` | 5 |
| 7 | `lib/data/services/export_service.dart` | 6 |
| 8 | `lib/data/services/pdf_templates/base_template.dart` | 5 |
| 9 | `lib/data/services/pdf_templates/classic_template.dart` | 5 |
| 10 | `lib/data/services/pdf_templates/modern_template.dart` | 5 |
| 11 | `lib/data/services/pdf_templates/minimal_template.dart` | 5 |
| 12 | `lib/data/services/pdf_templates/professional_template.dart` | 5 |
| 13 | `lib/data/models/recurring_invoice.dart` | 6 |
| 14 | `lib/presentation/screens/client_list_screen.dart` | 5 |
| 15 | `lib/presentation/screens/client_editor_screen.dart` | 5 |
| 16 | `test/models/invoice_test.dart` | 7 |
| 17 | `test/models/invoice_calculator_test.dart` | 7 |
| 18 | `test/utils/zatca_helper_test.dart` | 7 |
| 19 | `test/widgets/invoice_form_test.dart` | 7 |

### Files to Modify (18)
| # | Path | Phases |
|---|---|---|
| 1 | `lib/app.dart` | 1 |
| 2 | `lib/main.dart` | 3 |
| 3 | `lib/core/themes/app_theme.dart` | 2, 4 |
| 4 | `lib/data/database/database_helper.dart` | 2 |
| 5 | `lib/data/models/invoice.dart` | 2, 5 |
| 6 | `lib/data/models/invoice_template.dart` | 5 |
| 7 | `lib/data/repositories/invoice_repository.dart` | 5 |
| 8 | `lib/data/services/pdf_service.dart` | 1, 2, 4, 5 |
| 9 | `lib/presentation/providers/invoice_provider.dart` | 3, 5 |
| 10 | `lib/presentation/providers/settings_provider.dart` | 2, 5, 6 |
| 11 | `lib/presentation/screens/home_screen.dart` | 3, 5 |
| 12 | `lib/presentation/screens/invoice_editor_screen.dart` | 1, 4 |
| 13 | `lib/presentation/screens/invoice_list_screen.dart` | 3, 4 |
| 14 | `lib/presentation/screens/settings_screen.dart` | 4, 6 |
| 15 | `lib/presentation/widgets/invoice_form.dart` | 1, 3, 4 |
| 16 | `lib/presentation/widgets/client_section.dart` | 3 |
| 17 | `lib/presentation/widgets/company_section.dart` | 3 |
| 18 | `lib/presentation/widgets/invoice_details_section.dart` | 3 |
| — | `lib/presentation/widgets/items_section.dart` | 3 |
| — | `lib/presentation/widgets/invoice_form_controller.dart` | 3 |
| — | `pubspec.yaml` | 4, 5, 6 |
| — | `.gitignore` | 2 |
