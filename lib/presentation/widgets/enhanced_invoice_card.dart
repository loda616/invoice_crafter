import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/invoice.dart';
import '../../core/themes/app_theme.dart';

class EnhancedInvoiceCard extends StatelessWidget {
  final Invoice invoice;
  final VoidCallback? onTap;
  final Function(String action)? onAction;

  const EnhancedInvoiceCard({
    Key? key,
    required this.invoice,
    this.onTap,
    this.onAction,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    if (localizations == null) {
      return const SizedBox.shrink();
    }
    final dateFormat = DateFormat('dd/MM/yyyy');
    final currencyFormat = NumberFormat.currency(symbol: invoice.currency);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: _getStatusGradient(invoice.status),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              _buildClientInfo(context),
              const SizedBox(height: 16),
              _buildAmountAndDate(context, dateFormat, currencyFormat),
              const SizedBox(height: 16),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.getStatusBackgroundColor(invoice.status.name),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.getStatusColor(invoice.status.name),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppTheme.getStatusColor(invoice.status.name),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _getStatusLabel(invoice.status, localizations),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.getStatusColor(invoice.status.name),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            invoice.invoiceNumber,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClientInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          invoice.client.name,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        if (invoice.client.address.isNotEmpty)
          Text(
            invoice.client.address,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  Widget _buildAmountAndDate(
      BuildContext context,
      DateFormat dateFormat,
      NumberFormat currencyFormat,
      ) {
    final localizations = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizations.translate('total_amount') ?? 'Total Amount',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                currencyFormat.format(invoice.total),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              localizations.translate('creation_date') ?? 'Creation Date',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              dateFormat.format(invoice.date),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Row(
      children: [
        _buildInfoChip(
          context,
          icon: Icons.receipt_outlined,
          label: '${invoice.items.length} ${localizations.translate('items') ?? 'items'}',
        ),
        const SizedBox(width: 8),
        if (invoice.taxRate > 0)
          _buildInfoChip(
            context,
            icon: Icons.percent,
            label: '${invoice.taxRate.toStringAsFixed(0)}% ${localizations.translate('tax') ?? 'Tax'}',
          ),
        const Spacer(),
        PopupMenuButton<String>(
          onSelected: (action) => onAction?.call(action),
          icon: Icon(
            Icons.more_vert,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(localizations.translate('edit') ?? 'Edit'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            PopupMenuItem(
              value: 'pdf',
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf_outlined),
                title: Text(localizations.translate('generate_pdf') ?? 'Generate PDF'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            PopupMenuItem(
              value: 'share',
              child: ListTile(
                leading: const Icon(Icons.share_outlined),
                title: Text(localizations.translate('share') ?? 'Share'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            PopupMenuItem(
              value: 'print',
              child: ListTile(
                leading: const Icon(Icons.print_outlined),
                title: Text(localizations.translate('print') ?? 'Print'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text(localizations.translate('delete') ?? 'Delete', style: const TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoChip(BuildContext context, {required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  LinearGradient? _getStatusGradient(InvoiceStatus status) {
    final statusColor = AppTheme.getStatusColor(status.name);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        statusColor.withOpacity(0.02),
        statusColor.withOpacity(0.01),
      ],
    );
  }

  String _getStatusLabel(InvoiceStatus status, AppLocalizations localizations) {
    switch (status) {
      case InvoiceStatus.draft:
        return localizations.translate('draft') ?? 'Draft';
      case InvoiceStatus.sent:
        return localizations.translate('sent') ?? 'Sent';
      case InvoiceStatus.paid:
        return localizations.translate('paid') ?? 'Paid';
      case InvoiceStatus.overdue:
        return localizations.translate('overdue') ?? 'Overdue';
      case InvoiceStatus.cancelled:
        return localizations.translate('cancelled') ?? 'Cancelled';
    }
  }
}