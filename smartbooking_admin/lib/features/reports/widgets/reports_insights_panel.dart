import 'package:flutter/material.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../shared/widgets/smart_insights_card.dart';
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
    this.isLoading = false,
    this.isEmpty = false,
    this.selectedServiceName,
    this.selectedTechnicianName,
  });

  final DashboardSummary summary;
  final List<TopService> topServices;
  final List<RevenueByService> revenueByService;
  final TechnicianPerformanceReport? technicianPerformanceReport;
  final AppointmentsReport? appointmentsReport;
  final bool isLoading;
  final bool isEmpty;
  final String? selectedServiceName;
  final String? selectedTechnicianName;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SmartInsightsLoadingState();
    }

    if (isEmpty) {
      return const SmartInsightsEmptyState();
    }

    final topService = topServices.isEmpty ? null : topServices.first;
    final topTechnician = _topTechnician();

    return SmartInsightsCard(
      subtitle: 'Highlights for the selected report filters',
      children: [
        SmartInsightItem(
          icon: Icons.schedule_rounded,
          iconColor: Colors.white,
          title: 'Peak Hours',
          body: _peakHoursInsight(),
        ),
        SmartInsightItem(
          icon: Icons.trending_up_rounded,
          iconColor: const Color(0xFFBBF7D0),
          title: 'Top Service',
          body: _topServiceInsight(topService),
        ),
        SmartInsightAiSuggestion(
          message: _aiSuggestion(topService),
        ),
        SmartInsightItem(
          icon: Icons.payments_outlined,
          iconColor: const Color(0xFFE9D5FF),
          title: 'Payment Trend',
          body: _paymentTrendInsight(),
        ),
        SmartInsightItem(
          icon: Icons.engineering_outlined,
          iconColor: const Color(0xFFFDE68A),
          title: 'Technician Note',
          body: _technicianNote(topTechnician),
        ),
      ],
    );
  }

  String _peakHoursInsight() {
    final items = appointmentsReport?.items ?? const [];
    if (items.isEmpty) {
      if (summary.totalAppointments > 0) {
        return 'Review appointment times in the selected period to identify peak demand windows.';
      }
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
      return 'Peak booking hour is ${_formatHour(hour)} for the filtered period.';
    }

    final start = sorted[0].key;
    final end = sorted[1].key;
    final from = start <= end ? start : end;
    final to = start <= end ? end : start;
    return 'Highest booking volume between ${_formatHour(from)} – ${_formatHour(to + 1)} for the filtered period.';
  }

  String _topServiceInsight(TopService? topService) {
    if (selectedServiceName != null) {
      if (topService != null && topService.serviceName == selectedServiceName) {
        return '$selectedServiceName leads filtered results with ${topService.completedCount} completed bookings.';
      }
      return 'Filtered to $selectedServiceName. Review charts for service-specific performance.';
    }

    if (topService == null) {
      return 'Top services will appear once bookings are completed in the selected period.';
    }

    return '${topService.serviceName} is generating the most volume in the selected period.';
  }

  String _aiSuggestion(TopService? topService) {
    if (selectedServiceName != null) {
      return 'Consider extending availability for $selectedServiceName during peak hours to maximize filtered demand.';
    }

    if (topService == null) {
      return 'Increase availability during peak hours to capture more bookings in the selected period.';
    }

    return 'Customers who book ${topService.serviceName} often book maintenance afterwards.';
  }

  String _paymentTrendInsight() {
    if (summary.paidAppointmentsCount > 0) {
      return 'Upfront paid appointments in this period: ${summary.paidAppointmentsCount} (${CurrencyFormatter.format(summary.totalRevenue)}).';
    }
    return 'Paid appointments will appear here once payments are completed for the selected filters.';
  }

  String _technicianNote(TechnicianPerformanceRow? topTechnician) {
    if (selectedTechnicianName != null) {
      if (topTechnician != null && topTechnician.technicianName == selectedTechnicianName) {
        return '$selectedTechnicianName has a ${topTechnician.completionRate.toStringAsFixed(0)}% completion rate in the filtered period.';
      }
      return 'Showing insights for $selectedTechnicianName within the selected filters.';
    }

    if (topTechnician != null) {
      return '${topTechnician.technicianName} maintains the highest completion rate (${topTechnician.completionRate.toStringAsFixed(0)}%) in this period.';
    }

    return '${summary.activeTechniciansCount} active technicians are available for assignments.';
  }

  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour $period';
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
