import 'package:flutter/material.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../dashboard/models/dashboard_models.dart';

class ReportsRevenueByType extends StatelessWidget {
  const ReportsRevenueByType({
    super.key,
    required this.items,
    this.periodLabel = 'Last 30 Days',
  });

  final List<RevenueByService> items;
  final String periodLabel;

  static const _barColors = [
    AppTheme.primaryBlue,
    AppTheme.accentPurple,
    Color(0xFF6366F1),
    Color(0xFF818CF8),
    Color(0xFF94A3B8),
  ];

  @override
  Widget build(BuildContext context) {
    final topItems = items.take(5).toList();
    final maxRevenue = topItems.isEmpty
        ? 0.0
        : topItems.map((item) => item.revenue).reduce((a, b) => a > b ? a : b);

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionHeader(
            title: 'Revenue by Service Type',
            action: Text(
              periodLabel,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                  ),
            ),
          ),
          const SizedBox(height: 20),
          if (topItems.isEmpty)
            _RevenueEmptyState()
          else
            Column(
              children: topItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final progress = maxRevenue == 0 ? 0.0 : item.revenue / maxRevenue;

                return Padding(
                  padding: EdgeInsets.only(bottom: index == topItems.length - 1 ? 0 : 16),
                  child: _RevenueBarRow(
                    label: item.serviceName,
                    amount: CurrencyFormatter.format(item.revenue),
                    progress: progress,
                    color: _barColors[index % _barColors.length],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _RevenueBarRow extends StatelessWidget {
  const _RevenueBarRow({
    required this.label,
    required this.amount,
    required this.progress,
    required this.color,
  });

  final String label;
  final String amount;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Text(
              amount,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress.clamp(0, 1),
            minHeight: 8,
            backgroundColor: AppTheme.borderLight,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _RevenueEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bar_chart_outlined,
            size: 40,
            color: AppTheme.accentPurple.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 12),
          Text(
            'No paid revenue yet',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Revenue by service type will appear once payments are recorded.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted,
                  fontSize: 13,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
