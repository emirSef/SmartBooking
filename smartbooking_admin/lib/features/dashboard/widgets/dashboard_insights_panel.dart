import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../models/dashboard_models.dart';

class SmartInsightsPanel extends StatelessWidget {
  const SmartInsightsPanel({
    super.key,
    required this.summary,
    required this.topServices,
    required this.revenueByService,
  });

  final DashboardSummary summary;
  final List<TopService> topServices;
  final List<RevenueByService> revenueByService;

  @override
  Widget build(BuildContext context) {
    final topService = topServices.isEmpty ? null : topServices.first;
    final topRevenue = revenueByService.isEmpty
        ? null
        : revenueByService.reduce(
            (a, b) => a.revenue >= b.revenue ? a : b,
          );

    final insights = <String>[
      if (topService != null)
        'Top service: ${topService.serviceName} with ${topService.completedCount} completed bookings.'
      else
        'No completed services yet. Insights will appear after bookings are finished.',
      if (summary.averageCustomerRating != null)
        'Average customer rating is ${summary.averageCustomerRating!.toStringAsFixed(1)} out of 5.0.'
      else
        'Customer ratings will appear once reviews are submitted.',
      '${summary.activeTechniciansCount} active technicians are available for assignments.',
      if (topRevenue != null)
        'Total revenue ${CurrencyFormatter.format(summary.totalRevenue)} with ${topRevenue.serviceName} as the top earner.'
      else
        '${summary.paidAppointmentsCount} paid appointments recorded with ${CurrencyFormatter.format(summary.totalRevenue)} total revenue.',
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6D28D9), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentPurple.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Insights',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Actionable highlights from your data',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...insights.map(
            (insight) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      insight,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.95),
                            height: 1.45,
                            fontSize: 13,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.go('/reports'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('View Full Report'),
          ),
        ],
      ),
    );
  }
}
