import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/report_models.dart';
import 'report_scrollable_table.dart';

class ReportStatusChips {
  ReportStatusChips._();

  static StatusChip appointmentStatus(String statusName) {
    final lower = statusName.toLowerCase();
    if (lower.contains('complete')) {
      return StatusChip(label: statusName, variant: StatusChipVariant.success);
    }
    if (lower.contains('cancel')) {
      return StatusChip(label: statusName, variant: StatusChipVariant.danger);
    }
    if (lower.contains('confirm')) {
      return StatusChip(label: statusName, variant: StatusChipVariant.info);
    }
    if (lower.contains('pending')) {
      return StatusChip(label: statusName, variant: StatusChipVariant.warning);
    }
    if (lower.contains('progress')) {
      return StatusChip(label: statusName, variant: StatusChipVariant.purple);
    }
    return StatusChip(label: statusName, variant: StatusChipVariant.neutral);
  }

  static StatusChip paymentStatus(String? statusName) {
    final label = statusName?.trim().isNotEmpty == true ? statusName! : 'N/A';
    final lower = label.toLowerCase();

    if (lower.contains('paid') && !lower.contains('unpaid')) {
      return StatusChip(label: label, variant: StatusChipVariant.success);
    }
    if (lower.contains('unpaid') || lower.contains('pending')) {
      return StatusChip(label: label, variant: StatusChipVariant.warning);
    }
    if (lower.contains('refund')) {
      return StatusChip(label: label, variant: StatusChipVariant.info);
    }
    if (lower.contains('fail')) {
      return StatusChip(label: label, variant: StatusChipVariant.danger);
    }
    return StatusChip(label: label, variant: StatusChipVariant.neutral);
  }
}

class ReportDataPanel extends StatelessWidget {
  const ReportDataPanel({
    super.key,
    required this.type,
    required this.appointmentsReport,
    required this.revenueReport,
    required this.technicianPerformanceReport,
    required this.servicePopularityReport,
  });

  final ReportType type;
  final AppointmentsReport? appointmentsReport;
  final RevenueReport? revenueReport;
  final TechnicianPerformanceReport? technicianPerformanceReport;
  final ServicePopularityReport? servicePopularityReport;

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      ReportType.appointments => _AppointmentsReportTable(
          report: appointmentsReport!,
        ),
      ReportType.revenue => _RevenueReportTable(report: revenueReport!),
      ReportType.technicianPerformance => _TechnicianPerformanceTable(
          report: technicianPerformanceReport!,
        ),
      ReportType.servicePopularity => _ServicePopularityTable(
          report: servicePopularityReport!,
        ),
    };
  }
}

class _AppointmentsReportTable extends StatelessWidget {
  const _AppointmentsReportTable({required this.report});

  final AppointmentsReport report;
  static const _maxHeight = 380.0;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, yyyy HH:mm');

    if (report.items.isEmpty) {
      return const ReportTableCard(
        title: 'Appointments Report',
        subtitle: 'No appointments match the selected filters.',
        child: _EmptyReportMessage(
          message: 'No appointments match the selected filters.',
        ),
      );
    }

    return ReportTableCard(
      title: 'Appointments Report',
      subtitle:
          '${report.totalAppointments} appointments in the selected period',
      child: ReportScrollableTable(
        maxHeight: _maxHeight,
        minWidth: 980,
        footerText: report.items.length > 6
            ? 'Showing ${report.items.length} rows — scroll inside the table for more.'
            : '${report.items.length} appointment${report.items.length == 1 ? '' : 's'}',
        columns: const [
          DataColumn(label: Text('Customer')),
          DataColumn(label: Text('Service')),
          DataColumn(label: Text('Technician')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Start')),
          DataColumn(label: Text('Payment'), numeric: true),
          DataColumn(label: Text('Payment Status')),
        ],
        rows: report.items.map((item) {
          return DataRow(
            cells: [
              ReportTableCells.text(
                item.customerName,
                fontWeight: FontWeight.w600,
              ),
              ReportTableCells.text(item.serviceName),
              ReportTableCells.text(item.technicianName ?? 'Unassigned'),
              ReportTableCells.chip(
                ReportStatusChips.appointmentStatus(item.statusName),
              ),
              ReportTableCells.text(dateFormat.format(item.startAt.toLocal())),
              ReportTableCells.number(
                CurrencyFormatter.formatNullable(item.paymentAmount),
              ),
              ReportTableCells.chip(
                ReportStatusChips.paymentStatus(item.paymentStatusName),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _RevenueReportTable extends StatelessWidget {
  const _RevenueReportTable({required this.report});

  final RevenueReport report;
  static const _maxHeight = 380.0;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, yyyy HH:mm');

    if (report.items.isEmpty) {
      return const ReportTableCard(
        title: 'Revenue Report',
        subtitle: 'No revenue records match the selected filters.',
        child: _EmptyReportMessage(
          message: 'No revenue records match the selected filters.',
        ),
      );
    }

    return ReportTableCard(
      title: 'Revenue Report',
      subtitle:
          '${CurrencyFormatter.format(report.totalRevenue)} total • ${report.totalPayments} payments',
      child: ReportScrollableTable(
        maxHeight: _maxHeight,
        minWidth: 920,
        footerText: report.items.length > 6
            ? 'Showing ${report.items.length} transactions — scroll inside the table for more.'
            : '${report.items.length} transaction${report.items.length == 1 ? '' : 's'}',
        columns: const [
          DataColumn(label: Text('Service')),
          DataColumn(label: Text('Customer')),
          DataColumn(label: Text('Amount'), numeric: true),
          DataColumn(label: Text('Paid At')),
          DataColumn(label: Text('Method')),
        ],
        rows: report.items.map((item) {
          return DataRow(
            cells: [
              ReportTableCells.text(
                item.serviceName,
                fontWeight: FontWeight.w600,
              ),
              ReportTableCells.text(item.customerName),
              ReportTableCells.number(
                CurrencyFormatter.format(item.amount, currency: item.currency),
              ),
              ReportTableCells.text(
                item.paidAt == null
                    ? 'N/A'
                    : dateFormat.format(item.paidAt!.toLocal()),
              ),
              ReportTableCells.text(item.paymentMethodName),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _TechnicianPerformanceTable extends StatelessWidget {
  const _TechnicianPerformanceTable({required this.report});

  final TechnicianPerformanceReport report;
  static const _maxHeight = 360.0;

  @override
  Widget build(BuildContext context) {
    if (report.items.isEmpty) {
      return const ReportTableCard(
        title: 'Technician Performance',
        subtitle: 'No technician performance data for the selected filters.',
        child: _EmptyReportMessage(
          message: 'No technician performance data for the selected filters.',
        ),
      );
    }

    final avgCompletion = report.items.isEmpty
        ? 0.0
        : report.items.map((e) => e.completionRate).reduce((a, b) => a + b) /
            report.items.length;

    return ReportTableCard(
      title: 'Technician Performance',
      subtitle:
          '${report.items.length} technicians • ${avgCompletion.toStringAsFixed(1)}% avg completion',
      child: ReportScrollableTable(
        maxHeight: _maxHeight,
        minWidth: 860,
        footerText: report.items.length > 6
            ? 'Showing ${report.items.length} technicians — scroll inside the table for more.'
            : null,
        columns: const [
          DataColumn(label: Text('Technician')),
          DataColumn(label: Text('Assigned'), numeric: true),
          DataColumn(label: Text('Completed'), numeric: true),
          DataColumn(label: Text('Cancelled'), numeric: true),
          DataColumn(label: Text('Completion Rate'), numeric: true),
        ],
        rows: report.items.map((item) {
          return DataRow(
            cells: [
              ReportTableCells.text(
                item.technicianName,
                fontWeight: FontWeight.w600,
              ),
              ReportTableCells.number('${item.assignedAppointmentsCount}'),
              ReportTableCells.number('${item.completedAppointmentsCount}'),
              ReportTableCells.number('${item.cancellationCount}'),
              DataCell(
                Align(
                  alignment: Alignment.centerRight,
                  child: StatusChip(
                    label: '${item.completionRate.toStringAsFixed(1)}%',
                    variant: item.completionRate >= 90
                        ? StatusChipVariant.success
                        : item.completionRate >= 70
                            ? StatusChipVariant.info
                            : StatusChipVariant.warning,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _ServicePopularityTable extends StatelessWidget {
  const _ServicePopularityTable({required this.report});

  final ServicePopularityReport report;
  static const _maxHeight = 360.0;

  @override
  Widget build(BuildContext context) {
    if (report.items.isEmpty) {
      return const ReportTableCard(
        title: 'Service Popularity',
        subtitle: 'No service popularity data for the selected filters.',
        child: _EmptyReportMessage(
          message: 'No service popularity data for the selected filters.',
        ),
      );
    }

    final totalBookings = report.items
        .map((item) => item.totalAppointmentsCount)
        .fold<int>(0, (sum, count) => sum + count);

    return ReportTableCard(
      title: 'Service Popularity',
      subtitle: '$totalBookings total bookings across ${report.items.length} services',
      child: ReportScrollableTable(
        maxHeight: _maxHeight,
        minWidth: 860,
        footerText: report.items.length > 6
            ? 'Showing ${report.items.length} services — scroll inside the table for more.'
            : null,
        columns: const [
          DataColumn(label: Text('Service')),
          DataColumn(label: Text('Total Bookings'), numeric: true),
          DataColumn(label: Text('Completed'), numeric: true),
          DataColumn(label: Text('Avg. Rating'), numeric: true),
          DataColumn(label: Text('Reviews'), numeric: true),
        ],
        rows: report.items.map((item) {
          return DataRow(
            cells: [
              ReportTableCells.text(
                item.serviceName,
                fontWeight: FontWeight.w600,
              ),
              ReportTableCells.number('${item.totalAppointmentsCount}'),
              ReportTableCells.number('${item.completedAppointmentsCount}'),
              DataCell(
                Align(
                  alignment: Alignment.centerRight,
                  child: item.averageRating == null
                      ? const StatusChip(
                          label: 'N/A',
                          variant: StatusChipVariant.neutral,
                        )
                      : StatusChip(
                          label: '${item.averageRating!.toStringAsFixed(1)} ★',
                          variant: StatusChipVariant.purple,
                        ),
                ),
              ),
              ReportTableCells.number('${item.reviewCount}'),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _EmptyReportMessage extends StatelessWidget {
  const _EmptyReportMessage({required this.message});

  final String message;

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
            Icons.analytics_outlined,
            size: 40,
            color: AppTheme.primaryBlue.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted,
                ),
          ),
        ],
      ),
    );
  }
}
