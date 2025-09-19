import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/invoice.dart';
import '../../core/themes/app_theme.dart';

class ModernDashboardCards extends StatelessWidget {
  final double totalRevenue;
  final double pendingRevenue;
  final int totalInvoices;
  final int paidInvoices;
  final int overdueInvoices;

  const ModernDashboardCards({
    Key? key,
    required this.totalRevenue,
    required this.pendingRevenue,
    required this.totalInvoices,
    required this.paidInvoices,
    required this.overdueInvoices,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive grid based on available width
        final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
        final aspectRatio = constraints.maxWidth > 800 ? 1.8 : 1.4;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          childAspectRatio: aspectRatio,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          padding: const EdgeInsets.all(16),
          children: [
            _buildMetricCard(
              context,
              title: 'إجمالي الإيرادات',
              value: NumberFormat.currency(symbol: 'ر.س', locale: 'ar').format(totalRevenue),
              icon: Icons.trending_up,
              color: const Color(0xFF10B981),
              trend: '+12.5%',
              trendUp: true,
            ),
            _buildMetricCard(
              context,
              title: 'الإيرادات المعلقة',
              value: NumberFormat.currency(symbol: 'ر.س', locale: 'ar').format(pendingRevenue),
              icon: Icons.schedule,
              color: const Color(0xFFF59E0B),
              trend: '+8.2%',
              trendUp: true,
            ),
            _buildMetricCard(
              context,
              title: 'إجمالي الفواتير',
              value: totalInvoices.toString(),
              icon: Icons.receipt_long,
              color: const Color(0xFF3B82F6),
              trend: '+15',
              trendUp: true,
            ),
            _buildMetricCard(
              context,
              title: 'الفواتير المتأخرة',
              value: overdueInvoices.toString(),
              icon: Icons.warning_amber,
              color: const Color(0xFFEF4444),
              trend: '-3',
              trendUp: false,
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard(
      BuildContext context, {
        required String title,
        required String value,
        required IconData icon,
        required Color color,
        required String trend,
        required bool trendUp,
      }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF333333) : const Color(0xFFE5E5E5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: trendUp
                      ? const Color(0xFF10B981).withOpacity(0.1)
                      : const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      trendUp ? Icons.trending_up : Icons.trending_down,
                      size: 12,
                      color: trendUp
                          ? const Color(0xFF10B981)
                          : const Color(0xFFEF4444),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      trend,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: trendUp
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
