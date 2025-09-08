import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../../data/models/invoice.dart';

class InvoicePreview extends StatelessWidget {
  final Invoice invoice;

  const InvoicePreview({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    if (localizations == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return Container(
          color: Colors.grey[200],
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 800),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 40),
                      _buildInvoiceInfo(context),
                      const SizedBox(height: 40),
                      _buildPartyInfo(context),
                      const SizedBox(height: 40),
                      _buildItemsTable(context),
                      const SizedBox(height: 40),
                      _buildTotals(context),
                      if (invoice.notes.isNotEmpty) ...[
                        const SizedBox(height: 40),
                        _buildNotes(context),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final brandColor = invoice.company.brandColor ?? Theme.of(context).primaryColor;
    final localizations = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizations.translate('invoice') ?? 'Invoice',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: brandColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                invoice.company.name,
                style: Theme.of(context).textTheme.titleLarge,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Icon(Icons.business, size: 40, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceInfo(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final dueDate = invoice.date.add(Duration(days: invoice.paymentTerms.dueDays));
    final localizations = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Use column layout for narrow screens
          if (constraints.maxWidth < 400) {
            return Column(
              children: [
                _buildInfoItem(
                    localizations.translate('invoice_number') ?? 'Invoice Number',
                    invoice.invoiceNumber
                ),
                const SizedBox(height: 12),
                _buildInfoItem(
                    localizations.translate('invoice_date') ?? 'Invoice Date',
                    dateFormat.format(invoice.date)
                ),
                const SizedBox(height: 12),
                _buildInfoItem(
                    localizations.translate('due_date') ?? 'Due Date',
                    dateFormat.format(dueDate)
                ),
              ],
            );
          }

          // Use row layout for wider screens
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildInfoItem(
                  localizations.translate('invoice_number') ?? 'Invoice Number',
                  invoice.invoiceNumber
              )),
              const SizedBox(width: 16),
              Expanded(child: _buildInfoItem(
                  localizations.translate('invoice_date') ?? 'Invoice Date',
                  dateFormat.format(invoice.date)
              )),
              const SizedBox(width: 16),
              Expanded(child: _buildInfoItem(
                  localizations.translate('due_date') ?? 'Due Date',
                  dateFormat.format(dueDate)
              )),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildPartyInfo(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use column layout for narrow screens
        if (constraints.maxWidth < 500) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPartyColumn(localizations.translate('from') ?? 'From', _buildCompanyInfo()),
              const SizedBox(height: 24),
              _buildPartyColumn(localizations.translate('to') ?? 'To', _buildClientInfo()),
            ],
          );
        }

        // Use row layout for wider screens
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildPartyColumn(localizations.translate('from') ?? 'From', _buildCompanyInfo())),
            const SizedBox(width: 24),
            Expanded(child: _buildPartyColumn(localizations.translate('to') ?? 'To', _buildClientInfo())),
          ],
        );
      },
    );
  }

  Widget _buildPartyColumn(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        content,
      ],
    );
  }

  Widget _buildCompanyInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          invoice.company.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          invoice.company.address,
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
        const SizedBox(height: 2),
        Text(
          invoice.company.phone,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          invoice.company.email,
          overflow: TextOverflow.ellipsis,
        ),
        if (invoice.company.taxId != null) ...[
          const SizedBox(height: 2),
          Text(
            'Tax ID: ${invoice.company.taxId}',
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildClientInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          invoice.client.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          invoice.client.address,
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
        const SizedBox(height: 2),
        Text(
          invoice.client.phone,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          invoice.client.email,
          overflow: TextOverflow.ellipsis,
        ),
        if (invoice.client.taxId != null) ...[
          const SizedBox(height: 2),
          Text(
            'Tax ID: ${invoice.client.taxId}',
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildItemsTable(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        // For very narrow screens, show a simplified list instead of table
        if (constraints.maxWidth < 400) {
          return _buildItemsList(context);
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Table(
              border: TableBorder(
                horizontalInside: BorderSide(color: Colors.grey[300]!),
                bottom: BorderSide(color: Colors.grey[300]!),
              ),
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1.5),
                3: FlexColumnWidth(1.5),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                  ),
                  children: [
                    _buildTableHeader(localizations.translate('description') ?? 'Description'),
                    _buildTableHeader(localizations.translate('quantity') ?? 'Quantity', align: TextAlign.center),
                    _buildTableHeader(localizations.translate('price') ?? 'Price', align: TextAlign.end),
                    _buildTableHeader(localizations.translate('total') ?? 'Total', align: TextAlign.end),
                  ],
                ),
                ...invoice.items.map((item) => TableRow(
                  children: [
                    _buildTableCell(item.description),
                    _buildTableCell(item.quantity.toString(), align: TextAlign.center),
                    _buildTableCell(
                      NumberFormat.currency(symbol: invoice.currency, locale: 'ar').format(item.unitPrice),
                      align: TextAlign.end,
                    ),
                    _buildTableCell(
                      NumberFormat.currency(symbol: invoice.currency, locale: 'ar').format(item.total),
                      align: TextAlign.end,
                    ),
                  ],
                )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildItemsList(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Column(
      children: invoice.items.map((item) {
        final currencyFormat = NumberFormat.currency(symbol: invoice.currency, locale: 'ar');
        return Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.description,
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${localizations.translate('quantity') ?? 'Quantity'}: ${item.quantity}'),
                  Text('${localizations.translate('price') ?? 'Price'}: ${currencyFormat.format(item.unitPrice)}'),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${localizations.translate('total') ?? 'Total'}:'),
                  Text(
                    currencyFormat.format(item.total),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTableHeader(String text, {TextAlign align = TextAlign.start}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold),
        textAlign: align,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildTableCell(String text, {TextAlign align = TextAlign.start}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        textAlign: align,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildTotals(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: invoice.currency, locale: 'ar');
    final localizations = AppLocalizations.of(context)!;

    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Column(
          children: [
            _buildTotalRow(
                localizations.translate('subtotal') ?? 'Subtotal',
                currencyFormat.format(invoice.subtotal)
            ),
            if (invoice.taxRate > 0)
              _buildTotalRow(
                '${localizations.translate('tax') ?? 'Tax'} (${invoice.taxRate}%)',
                currencyFormat.format(invoice.taxAmount),
              ),
            if (invoice.discount > 0)
              _buildTotalRow(
                '${localizations.translate('discount') ?? 'Discount'} (${invoice.discount}%)',
                '- ${currencyFormat.format(invoice.discountAmount)}',
              ),
            const Divider(),
            _buildTotalRow(
              localizations.translate('total') ?? 'Total',
              currencyFormat.format(invoice.total),
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                fontSize: isTotal ? 18 : 14,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                fontSize: isTotal ? 18 : 14,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotes(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.translate('notes') ?? 'Notes',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          invoice.notes,
          overflow: TextOverflow.ellipsis,
          maxLines: 5,
        ),
      ],
    );
  }
}