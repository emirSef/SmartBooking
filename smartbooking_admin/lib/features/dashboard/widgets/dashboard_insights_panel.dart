import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../shared/widgets/smart_insights_card.dart';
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

    return SmartInsightsCard(
      footer: OutlinedButton(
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
      children: insights.map((insight) => SmartInsightBullet(text: insight)).toList(),
    );
  }
}
