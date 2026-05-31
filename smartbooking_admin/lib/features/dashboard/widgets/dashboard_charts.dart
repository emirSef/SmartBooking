import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/dashboard_models.dart';

class AppointmentsChart extends StatelessWidget {
  const AppointmentsChart({super.key, required this.items});

  final List<AppointmentsByDay> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SectionHeader(
            title: 'Appointments by Day',
            subtitle: 'Daily booking volume across the selected period',
          ),
          const SizedBox(height: 20),
          if (items.isEmpty)
            const _ChartEmptyState(
              icon: Icons.event_busy_outlined,
              title: 'No appointment trend yet',
              message: 'Appointment activity will appear here once bookings are recorded.',
            )
          else
            SizedBox(
              height: 280,
              child: LineChart(
                LineChartData(
                  minY: 0,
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
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 36),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= items.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('MMM d').format(items[index].date),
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
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: AppTheme.primaryBlue,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primaryBlue.withValues(alpha: 0.12),
                      ),
                      spots: [
                        for (var i = 0; i < items.length; i++)
                          FlSpot(i.toDouble(), items[i].count.toDouble()),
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

class RevenueChart extends StatelessWidget {
  const RevenueChart({super.key, required this.items});

  final List<RevenueByService> items;

  @override
  Widget build(BuildContext context) {
    final topItems = items.take(6).toList();

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SectionHeader(
            title: 'Revenue by Service',
            subtitle: 'Paid revenue grouped by service category',
          ),
          const SizedBox(height: 20),
          if (items.isEmpty)
            const _ChartEmptyState(
              icon: Icons.bar_chart_outlined,
              title: 'No paid revenue yet',
              message:
                  'Revenue by service will appear here once payments are completed and recorded.',
              accentColor: AppTheme.accentPurple,
            )
          else ...[
            SizedBox(
              height: 280,
              child: BarChart(
                BarChartData(
                  minY: 0,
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
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 44),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 48,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= topItems.length) {
                            return const SizedBox.shrink();
                          }
                          final name = topItems[index].serviceName;
                          final shortName =
                              name.length > 10 ? '${name.substring(0, 10)}…' : name;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              shortName,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.textMuted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    for (var i = 0; i < topItems.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: topItems[i].revenue,
                            width: 26,
                            borderRadius: BorderRadius.circular(8),
                            gradient: AppTheme.brandGradient,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Values shown in ${CurrencyFormatter.currencyCode}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textHint,
                    fontSize: 12,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class TopServicesList extends StatelessWidget {
  const TopServicesList({super.key, required this.items});

  final List<TopService> items;

  @override
  Widget build(BuildContext context) {
    final topItems = items.take(5).toList();

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SectionHeader(
            title: 'Top Services',
            subtitle: 'Most completed services with customer feedback',
          ),
          const SizedBox(height: 16),
          if (topItems.isEmpty)
            const _ChartEmptyState(
              icon: Icons.handyman_outlined,
              title: 'No top services yet',
              message: 'Completed services with reviews will be ranked here.',
              compact: true,
            )
          else
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Column(
                children: topItems.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isLast = index == topItems.length - 1;

                  return Column(
                    children: [
                      _TopServiceRow(rank: index + 1, item: item),
                      if (!isLast) const Divider(height: 1, indent: 68),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _TopServiceRow extends StatelessWidget {
  const _TopServiceRow({
    required this.rank,
    required this.item,
  });

  final int rank;
  final TopService item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: rank == 1
                  ? AppTheme.brandGradient
                  : null,
              color: rank == 1 ? null : AppTheme.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: rank == 1 ? null : Border.all(color: AppTheme.borderLight),
            ),
            child: Text(
              '$rank',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: rank == 1 ? Colors.white : AppTheme.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.serviceName,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.completedCount} completed • ${item.reviewCount} reviews',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                ),
              ],
            ),
          ),
          StatusChip(
            label: item.averageRating == null
                ? 'No rating'
                : '${item.averageRating!.toStringAsFixed(1)} ★',
            variant: item.averageRating == null
                ? StatusChipVariant.neutral
                : StatusChipVariant.purple,
          ),
        ],
      ),
    );
  }
}

class _ChartEmptyState extends StatelessWidget {
  const _ChartEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.compact = false,
    this.accentColor = AppTheme.primaryBlue,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool compact;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 160 : 280,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        border: Border.all(color: AppTheme.borderLight),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: accentColor.withValues(alpha: 0.75),
              size: 26,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
          ),
        ],
      ),
    );
  }
}
