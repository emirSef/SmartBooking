import 'package:flutter/material.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../dashboard/models/dashboard_models.dart';

class ReportsKpiRow extends StatelessWidget {
  const ReportsKpiRow({
    super.key,
    required this.summary,
  });

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = _cardWidth(constraints.maxWidth);

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: cardWidth,
              child: _ReportsKpiCard(
                label: 'Total Appointments',
                value: '${summary.totalAppointments}',
                badge: summary.totalAppointments > 0
                    ? '${summary.confirmedAppointments} confirmed'
                    : null,
                icon: Icons.event_available_outlined,
                accentColor: AppTheme.primaryBlue,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _ReportsKpiCard(
                label: 'Total Revenue',
                value: _formatCompactRevenue(summary.totalRevenue),
                badge: summary.totalRevenue > 0 ? 'period total' : null,
                icon: Icons.payments_outlined,
                accentColor: AppTheme.accentPurple,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _ReportsKpiCard(
                label: 'Completed Services',
                value: '${summary.completedAppointments}',
                badge: summary.totalAppointments > 0
                    ? '${((summary.completedAppointments / summary.totalAppointments) * 100).toStringAsFixed(1)}% rate'
                    : null,
                icon: Icons.task_alt_outlined,
                accentColor: AppTheme.success,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _ReportsKpiCard(
                label: 'Paid Appointments',
                value: '${summary.paidAppointmentsCount}',
                badge: summary.paidAppointmentsCount > 0
                    ? '${summary.paidAppointmentsCount} payments'
                    : null,
                icon: Icons.receipt_long_outlined,
                accentColor: AppTheme.primaryBlue,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _ReportsKpiCard(
                label: 'Customer Sat.',
                value: summary.averageCustomerRating == null
                    ? 'N/A'
                    : '${summary.averageCustomerRating!.toStringAsFixed(1)}/5',
                badge: summary.averageCustomerRating == null
                    ? 'No reviews yet'
                    : '★★★★★'.substring(
                        0,
                        summary.averageCustomerRating!.round().clamp(1, 5),
                      ),
                icon: Icons.star_outline_rounded,
                accentColor: const Color(0xFFF59E0B),
              ),
            ),
          ],
        );
      },
    );
  }

  double _cardWidth(double maxWidth) {
    if (maxWidth >= 1200) {
      return (maxWidth - 64) / 5;
    }
    if (maxWidth >= 900) {
      return (maxWidth - 32) / 3;
    }
    if (maxWidth >= 640) {
      return (maxWidth - 16) / 2;
    }
    return maxWidth;
  }

  static String _formatCompactRevenue(double amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}k ${CurrencyFormatter.currencyCode}';
    }
    return CurrencyFormatter.format(amount);
  }
}

class _ReportsKpiCard extends StatelessWidget {
  const _ReportsKpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.badge,
  });

  final String label;
  final String value;
  final String? badge;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 20),
              ),
              const Spacer(),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: AppTheme.success,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  height: 1,
                  letterSpacing: -0.6,
                ),
          ),
        ],
      ),
    );
  }
}
