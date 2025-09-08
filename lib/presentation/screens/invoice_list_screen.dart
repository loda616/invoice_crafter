import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/localization/app_localizations.dart';
import '../providers/invoice_provider.dart';
import '../../data/models/invoice.dart';
import 'invoice_editor_screen.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  final _searchController = TextEditingController();
  InvoiceStatus? _filterStatus;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('invoices') ?? 'Invoices'),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _buildInvoiceList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const InvoiceEditorScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBar() {
    final localizations = AppLocalizations.of(context);
    if (localizations == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: localizations.translate('search_invoices') ?? 'Search Invoices...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onChanged: (value) => setState(() {}),
      ),
    );
  }

  Widget _buildInvoiceList() {
    final localizations = AppLocalizations.of(context);
    if (localizations == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Consumer<InvoiceProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        var invoices = provider.searchInvoices(_searchController.text);
        if (_filterStatus != null) {
          invoices = invoices.where((inv) => inv.status == _filterStatus).toList();
        }

        if (invoices.isEmpty) {
          return Center(
            child: Text(localizations.translate('no_invoices_found') ?? 'No invoices found'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: invoices.length,
          itemBuilder: (context, index) {
            return _buildInvoiceCard(invoices[index]);
          },
        );
      },
    );
  }

  Widget _buildInvoiceCard(Invoice invoice) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final currencyFormat = NumberFormat.currency(symbol: invoice.currency);
    final localizations = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InvoiceEditorScreen(invoice: invoice),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // First row: Invoice number and status
              Row(
                children: [
                  Expanded(
                    child: Text(
                      invoice.invoiceNumber,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              const SizedBox(height: 8),
              // Second row: Client name and total amount
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invoice.client.name,
                          style: TextStyle(color: Colors.grey[600]),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(invoice.date),
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          currencyFormat.format(invoice.total),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) => _handleInvoiceAction(value, invoice),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(localizations.translate('edit') ?? 'Edit'),
                          ),
                          PopupMenuItem(
                            value: 'pdf',
                            child: Text(localizations.translate('generate_pdf') ?? 'Generate PDF'),
                          ),
                          PopupMenuItem(
                            value: 'print',
                            child: Text(localizations.translate('print') ?? 'Print'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(localizations.translate('delete') ?? 'Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }


  void _showFilterMenu() {
    final localizations = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.translate('filter_by_status') ?? 'Filter by status',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: Text(localizations.translate('all') ?? 'All'),
                        selected: _filterStatus == null,
                        onSelected: (selected) {
                          setState(() => _filterStatus = null);
                          Navigator.pop(context);
                          this.setState(() {});
                        },
                      ),
                      ...InvoiceStatus.values.map((status) {
                        return FilterChip(
                          label: Text(localizations.translate(status.name) ?? status.name),
                          selected: _filterStatus == status,
                          onSelected: (selected) {
                            setState(() => _filterStatus = selected ? status : null);
                            Navigator.pop(context);
                            this.setState(() {});
                          },
                        );
                      }),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _handleInvoiceAction(String action, Invoice invoice) {
    final provider = context.read<InvoiceProvider>();
    final localizations = AppLocalizations.of(context)!;

    switch (action) {
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InvoiceEditorScreen(invoice: invoice),
          ),
        );
        break;
      case 'pdf':
        provider.generatePDF(invoice).then((success) {
          if (!success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(localizations.translate('failed_to_generate_pdf') ?? 'Failed to generate PDF')),
            );
          }
        });
        break;
      case 'print':
        provider.printInvoice(invoice).then((success) {
          if (!success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(localizations.translate('failed_to_print') ?? 'Failed to print')),
            );
          }
        });
        break;
      case 'delete':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(localizations.translate('delete_invoice') ?? 'Delete Invoice'),
            content: Text(localizations.translate('are_you_sure_delete_invoice') ?? 'Are you sure you want to delete this invoice?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(localizations.translate('cancel') ?? 'Cancel'),
              ),
              TextButton(
                onPressed: () {
                  provider.deleteInvoice(invoice.id).then((success) {
                    Navigator.pop(context);
                    if (!success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(localizations.translate('failed_to_delete_invoice') ?? 'Failed to delete invoice')),
                      );
                    }
                  });
                },
                child: Text(localizations.translate('delete') ?? 'Delete'),
              ),
            ],
          ),
        );
        break;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}