import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/localization/app_localizations.dart';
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.invoice == null) {
      _currentInvoice = _createNewInvoice();
    } else {
      _currentInvoice = widget.invoice!;
    }
  }

  Invoice _createNewInvoice() {
    final settings = context.read<SettingsProvider>();
    final company = settings.getCompanyForInvoice();
    final localizations = AppLocalizations.of(context)!;

    return Invoice(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      invoiceNumber: 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      date: DateTime.now(),
      company: company,
      client: Client(
        id: '1',
        name: localizations.translate('client_name') ?? 'Client Name',
        address: localizations.translate('client_address') ?? 'Client Address',
        phone: localizations.translate('client_phone') ?? 'Client Phone',
        email: localizations.translate('client_email') ?? 'Client Email',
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
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('invoice_editor') ?? 'Invoice Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveInvoice,
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.picture_as_pdf),
            label: Text(localizations.translate('generate_pdf') ?? 'Generate PDF'),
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
    final localizations = AppLocalizations.of(context);
    if (localizations == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('invoice_editor') ?? 'Invoice Editor'),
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
                _buildPageIndicator(localizations.translate('edit') ?? 'Edit', 0),
                const SizedBox(width: 16),
                _buildPageIndicator(localizations.translate('preview') ?? 'Preview', 1),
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
    final localizations = AppLocalizations.of(context)!;
    context.read<InvoiceProvider>().saveInvoice(_currentInvoice);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizations.translate('invoice_saved_successfully') ?? 'Invoice saved successfully'),
      ),
    );
  }

  void _generatePDF() {
    context.read<InvoiceProvider>().generatePDF(_currentInvoice);
  }
}