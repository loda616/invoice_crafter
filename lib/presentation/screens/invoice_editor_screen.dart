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
  // Ensure initialization happens once (context-safe)
  bool _isInitialized = false;
  // Form key for validating the invoice form (Phase CI-4)
  GlobalKey<InvoiceFormState> _formKey = GlobalKey<InvoiceFormState>();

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

  Invoice _createNewInvoice() {
    final settings = context.read<SettingsProvider>();
    final company = settings.getCompanyForInvoice();

    return Invoice(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      invoiceNumber: 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      date: DateTime.now(),
      company: company,
      client: Client(
        id: '1',
        name: 'اسم العميل',
        address: 'عنوان العميل',
        phone: 'هاتف العميل',
        email: 'بريد العميل الإلكتروني',
      ),
      items: [],
      paymentTerms: PaymentTerms(dueDays: 30),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return ResponsiveBuilder(
          builder: (context, sizingInformation) {
            if (sizingInformation.deviceScreenType == DeviceScreenType.desktop) {
              return _buildDesktopLayout();
            } else {
              return _buildMobileLayout();
            }
          },
        );
      },
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('محرر الفاتورة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveInvoice,
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('إنشاء PDF'),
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
              key: _formKey,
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

  Widget _buildMobileLayout() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('محرر الفاتورة'),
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
                _buildPageIndicator('تعديل', 0),
                const SizedBox(width: 16),
                _buildPageIndicator('معاينة', 1),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (page) => setState(() => _currentPage = page),
              children: [
                InvoiceForm(
                  key: _formKey,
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

  Future<void> _saveInvoice() async {
    // Validate the child form if available
    bool isValid = true;
    if (_formKey.currentState != null) {
      isValid = _formKey.currentState!.validate();
    }
    if (!isValid) return;

    final success = await context.read<InvoiceProvider>().saveInvoice(_currentInvoice);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'تم حفظ الفاتورة بنجاح' : 'فشل حفظ الفاتورة'),
        backgroundColor: success ? null : Colors.red,
      ),
    );
  }

  Future<void> _generatePDF() async {
    // Show a loading indicator while generating
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    final success = await context.read<InvoiceProvider>().generatePDF(_currentInvoice);
    if (!mounted) return;
    Navigator.of(context).pop(); // Dismiss loading
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'تم إنشاء PDF بنجاح' : 'فشل إنشاء PDF'),
        backgroundColor: success ? null : Colors.red,
      ),
    );
  }
}
