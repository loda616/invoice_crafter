import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../providers/invoice_provider.dart';
import '../widgets/invoice_form.dart';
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
    return Invoice(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      invoiceNumber: 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      date: DateTime.now(),
      company: Company(
        name: 'اسم الشركة',
        address: 'عنوان الشركة',
        phone: 'رقم الهاتف',
        email: 'البريد الإلكتروني',
      ),
      client: Client(
        id: '1',
        name: 'اسم العميل',
        address: 'عنوان العميل',
        phone: 'رقم هاتف العميل',
        email: 'بريد العميل',
      ),
      items: [],
      paymentTerms: PaymentTerms(dueDays: 30),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ResponsiveBuilder(
        builder: (context, sizingInformation) {
          if (sizingInformation.deviceScreenType == DeviceScreenType.desktop) {
            return _buildDesktopLayout();
          } else {
            return _buildMobileLayout();
          }
        },
      ),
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
                _buildPageIndicator('تحرير', 0),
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
    context.read<InvoiceProvider>().saveInvoice(_currentInvoice);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الفاتورة بنجاح')),
    );
  }

  void _generatePDF() {
    context.read<InvoiceProvider>().generatePDF(_currentInvoice);
  }
}