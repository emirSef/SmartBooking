import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../models/appointment_models.dart';

class AppointmentInsightsPanel extends StatelessWidget {
  const AppointmentInsightsPanel({
    super.key,
    required this.items,
  });

  final List<AppointmentListItem> items;

  String _peakHoursText() {
    if (items.isEmpty) {
      return 'Peak booking hours are typically between 2 PM – 5 PM.';
    }

    final hourCounts = <int, int>{};
    for (final item in items) {
      final hour = item.startAt.toLocal().hour;
      hourCounts[hour] = (hourCounts[hour] ?? 0) + 1;
    }

    final sorted = hourCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sorted.isEmpty) {
      return 'Peak booking hours are typically between 2 PM – 5 PM.';
    }

    final peak = sorted.first.key;
    final period = peak >= 12 ? 'PM' : 'AM';
    final displayHour = peak % 12 == 0 ? 12 : peak % 12;
    return 'Peak booking hours today: $displayHour $period – ${displayHour + 1} $period.';
  }

  String _topServiceText() {
    if (items.isEmpty) {
      return 'Most requested services will appear once bookings are recorded.';
    }

    final counts = <String, int>{};
    for (final item in items) {
      counts[item.serviceName] = (counts[item.serviceName] ?? 0) + 1;
    }

    final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return 'Most requested service: ${top.key} (${top.value} bookings).';
  }

  String _technicianNoteText() {
    if (items.isEmpty) {
      return 'Technician availability updates will appear here.';
    }

    final assigned = items.where((item) => item.technicianName != null).length;
    final unassigned = items.length - assigned;
    if (unassigned > 0) {
      return '$unassigned appointment${unassigned == 1 ? '' : 's'} still need a technician assignment.';
    }
    return 'All visible appointments have assigned technicians.';
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppTheme.primaryBlue,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Smart Insights',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InsightLine(
            icon: Icons.schedule_rounded,
            text: _peakHoursText(),
          ),
          const SizedBox(height: 10),
          _InsightLine(
            icon: Icons.trending_up_rounded,
            text: _topServiceText(),
          ),
          const SizedBox(height: 10),
          _InsightLine(
            icon: Icons.engineering_outlined,
            text: _technicianNoteText(),
          ),
        ],
      ),
    );
  }
}

class _InsightLine extends StatelessWidget {
  const _InsightLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  height: 1.45,
                ),
          ),
        ),
      ],
    );
  }
}
