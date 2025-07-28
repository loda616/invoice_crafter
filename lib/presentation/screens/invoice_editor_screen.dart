import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../providers/invoice_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/invoice_form.dart' hide SizedBox;
import '../widgets/invoice_preview.dart';
import '../../data/models/invoice.dart';

class InvoiceEditorScreen extends StatefulWidget {
  final Invoice? invoice;

  const InvoiceEditorScreen({super.key, this.invoice});

  @override
  State<InvoiceEditorScreen> createState() => _InvoiceEditorScreenState();
}

class _InvoiceEditorScreenState extends State<InvoiceEditorScreen> {
  late Invoice _currentInvoice;
  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _currentInvoice = widget.invoice ?? _createNewInvoice();
  }

  Invoice _createNewInvoice() {
    final settings = context.read<SettingsProvider>();
    final company = settings.getCompanyForInvoice();
    final isArabic = settings.locale.languageCode == 'ar';

    return Invoice(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      invoiceNumber: 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      date: DateTime.now(),
      company: company,
      client: Client(
        id: '1',
        name: isArabic ? 'اسم العميل' : 'Client Name',
        address: isArabic ? 'عنوان العميل' : 'Client Address',
        phone: isArabic ? 'رقم هاتف العميل' : 'Client Phone',
        email: isArabic ? 'بريد العميل' : 'Client Email',
      ),
      items: [],
      paymentTerms: PaymentTerms(dueDays: 30),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final isArabic = settings.locale.languageCode == 'ar';

        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: ResponsiveBuilder(
            builder: (context, sizingInformation) {
              if (sizingInformation.deviceScreenType == DeviceScreenType.desktop) {
                return _buildDesktopLayout(isArabic);
              } else {
                return _buildMobileLayout(isArabic);
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildDesktopLayout(bool isArabic) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'محرر الفاتورة' : 'Invoice Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveInvoice,
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.picture_as_pdf),
            label: Text(isArabic ? 'إنشاء PDF' : 'Generate PDF'),
            onPressed: _generatePDF,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 1,
            child: InvoiceForm(
              invoice: _currentInvoice,
              onInvoiceChanged: (invoice) {
                setState(() {
                  _currentInvoice = invoice;
                });
              },
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 1,
            child: InvoicePreview(invoice: _currentInvoice),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(bool isArabic) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'محرر الفاتورة' : 'Invoice Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveInvoice,
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _generatePDF,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildPageIndicator(isArabic ? 'تحرير' : 'Edit', 0),
                const SizedBox(width: 16),
                _buildPageIndicator(isArabic ? 'معاينة' : 'Preview', 1),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (page) => setState(() => _currentPage = page),
              children: [
                InvoiceForm(
                  invoice: _currentInvoice,
                  onInvoiceChanged: (invoice) {
                    setState(() {
                      _currentInvoice = invoice;
                    });
                  },
                ),
                InvoicePreview(invoice: _currentInvoice),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicator(String label, int page) {
    final isActive = _currentPage == page;
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          page,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  void _saveInvoice() {
    final settings = context.read<SettingsProvider>();
    final isArabic = settings.locale.languageCode == 'ar';

    context.read<InvoiceProvider>().saveInvoice(_currentInvoice);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isArabic ? 'تم حفظ الفاتورة بنجاح' : 'Invoice saved successfully'),
      ),
    );
  }

  void _generatePDF() {
    context.read<InvoiceProvider>().generatePDF(_currentInvoice);
  }
}