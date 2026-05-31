import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../dashboard/models/dashboard_models.dart';

class ReportsAppointmentsChart extends StatelessWidget {
  const ReportsAppointmentsChart({
    super.key,
    required this.items,
  });

  final List<AppointmentsByDay> items;

  static const _weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  List<int> _countsByWeekday() {
    final counts = List<int>.filled(7, 0);
    for (final item in items) {
      final weekdayIndex = item.date.weekday - 1;
      counts[weekdayIndex] += item.count;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final counts = _countsByWeekday();
    final maxCount = counts.fold<int>(0, (max, value) => value > max ? value : max);
    final peakIndex = counts.indexOf(maxCount);

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionHeader(
            title: 'Appointments by Day',
            action: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_horiz_rounded),
              tooltip: 'Chart options',
            ),
          ),
          const SizedBox(height: 20),
          if (items.isEmpty || maxCount == 0)
            const _ChartEmptyState()
          else
            SizedBox(
              height: 260,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: maxCount == 0 ? 10 : (maxCount * 1.25).ceilToDouble(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => const FlLine(
                      color: AppTheme.borderLight,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: maxCount <= 15 ? 5 : (maxCount / 4).ceilToDouble(),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= _weekdayLabels.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _weekdayLabels[index],
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    for (var i = 0; i < 7; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: counts[i].toDouble(),
                            width: 28,
                            borderRadius: BorderRadius.circular(8),
                            color: i == peakIndex
                                ? AppTheme.accentPurple
                                : AppTheme.primaryBlue.withValues(alpha: 0.35),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChartEmptyState extends StatelessWidget {
  const _ChartEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.event_busy_outlined,
            size: 40,
            color: AppTheme.primaryBlue.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 12),
          Text(
            'No appointment trend yet',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Appointment activity will appear here once bookings are recorded.',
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
