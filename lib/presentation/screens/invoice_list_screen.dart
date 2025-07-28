import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('الفواتير'),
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
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'البحث في الفواتير...',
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
          return const Center(
            child: Text('لا توجد فواتير'),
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
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('تعديل'),
                          ),
                          const PopupMenuItem(
                            value: 'pdf',
                            child: Text('إنشاء PDF'),
                          ),
                          const PopupMenuItem(
                            value: 'print',
                            child: Text('طباعة'),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('حذف'),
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
                  const Text(
                    'تصفية حسب الحالة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('الكل'),
                        selected: _filterStatus == null,
                        onSelected: (selected) {
                          setState(() => _filterStatus = null);
                          Navigator.pop(context);
                          this.setState(() {});
                        },
                      ),
                      ...InvoiceStatus.values.map((status) {
                        String statusLabel;
                        switch (status) {
                          case InvoiceStatus.draft:
                            statusLabel = 'مسودة';
                            break;
                          case InvoiceStatus.sent:
                            statusLabel = 'مرسلة';
                            break;
                          case InvoiceStatus.paid:
                            statusLabel = 'مدفوعة';
                            break;
                          case InvoiceStatus.overdue:
                            statusLabel = 'متأخرة';
                            break;
                          case InvoiceStatus.cancelled:
                            statusLabel = 'ملغاة';
                            break;
                        }

                        return FilterChip(
                          label: Text(statusLabel),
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
              const SnackBar(content: Text('فشل في إنشاء PDF')),
            );
          }
        });
        break;
      case 'print':
        provider.printInvoice(invoice).then((success) {
          if (!success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('فشل في الطباعة')),
            );
          }
        });
        break;
      case 'delete':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('حذف الفاتورة'),
            content: const Text('هل أنت متأكد من حذف هذه الفاتورة؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  provider.deleteInvoice(invoice.id).then((success) {
                    Navigator.pop(context);
                    if (!success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('فشل في حذف الفاتورة')),
                      );
                    }
                  });
                },
                child: const Text('حذف'),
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