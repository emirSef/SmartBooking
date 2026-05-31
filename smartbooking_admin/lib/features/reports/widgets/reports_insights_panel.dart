import 'package:flutter/material.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../dashboard/models/dashboard_models.dart';
import '../models/report_models.dart';

class ReportsInsightsPanel extends StatelessWidget {
  const ReportsInsightsPanel({
    super.key,
    required this.summary,
    required this.topServices,
    required this.revenueByService,
    this.technicianPerformanceReport,
    this.appointmentsReport,
  });

  final DashboardSummary summary;
  final List<TopService> topServices;
  final List<RevenueByService> revenueByService;
  final TechnicianPerformanceReport? technicianPerformanceReport;
  final AppointmentsReport? appointmentsReport;

  String? _peakHoursInsight() {
    final items = appointmentsReport?.items ?? const [];
    if (items.isEmpty) {
      return 'Highest booking volume typically occurs between 2 PM – 5 PM.';
    }

    final hourCounts = <int, int>{};
    for (final item in items) {
      final hour = item.startAt.toLocal().hour;
      hourCounts[hour] = (hourCounts[hour] ?? 0) + 1;
    }

    final sorted = hourCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sorted.length < 2) {
      final hour = sorted.first.key;
      return 'Peak booking hour is ${_formatHour(hour)}.';
    }

    final start = sorted[0].key;
    final end = sorted[1].key;
    final from = start <= end ? start : end;
    final to = start <= end ? end : start;
    return 'Highest booking volume between ${_formatHour(from)} – ${_formatHour(to + 1)}.';
  }

  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour $period';
  }

  @override
  Widget build(BuildContext context) {
    final topService = topServices.isEmpty ? null : topServices.first;
    final topTechnician = _topTechnician();

    return AppCard(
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
                  color: AppTheme.primaryBlue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppTheme.primaryBlue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Smart Insights',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _InsightRow(
            icon: Icons.schedule_rounded,
            iconColor: AppTheme.primaryBlue,
            title: 'Peak Hours',
            body: _peakHoursInsight() ??
                'Highest booking volume between 2 PM – 5 PM.',
          ),
          _InsightRow(
            icon: Icons.trending_up_rounded,
            iconColor: AppTheme.success,
            title: 'Top Service',
            body: topService == null
                ? 'Top services will appear once bookings are completed.'
                : '${topService.serviceName} is generating the most volume this week.',
          ),
          _AiSuggestionCard(
            message: topService == null
                ? 'Increase availability during peak hours to capture more bookings.'
                : 'Customers who book ${topService.serviceName} often book maintenance afterwards.',
          ),
          _InsightRow(
            icon: Icons.payments_outlined,
            iconColor: AppTheme.accentPurple,
            title: 'Payment Trend',
            body: summary.paidAppointmentsCount > 0
                ? 'Upfront paid appointments recorded: ${summary.paidAppointmentsCount} (${CurrencyFormatter.format(summary.totalRevenue)}).'
                : 'Paid appointments will appear here once payments are completed.',
          ),
          _InsightRow(
            icon: Icons.engineering_outlined,
            iconColor: const Color(0xFFF59E0B),
            title: 'Technician Note',
            body: topTechnician == null
                ? '${summary.activeTechniciansCount} active technicians are available for assignments.'
                : '${topTechnician.technicianName} maintains the highest completion rate (${topTechnician.completionRate.toStringAsFixed(0)}%).',
          ),
        ],
      ),
    );
  }

  TechnicianPerformanceRow? _topTechnician() {
    final items = technicianPerformanceReport?.items ?? const [];
    if (items.isEmpty) {
      return null;
    }
    return items.reduce(
      (a, b) => a.completionRate >= b.completionRate ? a : b,
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                        height: 1.45,
                        fontSize: 13,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AiSuggestionCard extends StatelessWidget {
  const _AiSuggestionCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.accentPurple.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.psychology_outlined,
            color: AppTheme.accentPurple,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Suggestion',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppTheme.accentPurple,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                        height: 1.45,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
