import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/report_models.dart';
import 'report_scrollable_table.dart';

class GeneratedReportRow {
  const GeneratedReportRow({
    required this.name,
    required this.type,
    required this.reportType,
    required this.categoryLabel,
    this.supportsPdfDownload = false,
  });

  final String name;
  final String type;
  final String categoryLabel;
  final ReportType reportType;
  final bool supportsPdfDownload;
}

class GeneratedReportsTable extends StatelessWidget {
  const GeneratedReportsTable({
    super.key,
    required this.filter,
    required this.state,
    required this.onView,
    required this.onDownload,
    required this.isBusy,
  });

  final ReportsFilter filter;
  final ReportsStateView state;
  final ValueChanged<ReportType> onView;
  final ValueChanged<ReportType> onDownload;
  final bool isBusy;

  static const _rows = [
    GeneratedReportRow(
      name: 'Monthly Appointments Report',
      type: 'Operational',
      categoryLabel: 'Appointments',
      reportType: ReportType.appointments,
      supportsPdfDownload: true,
    ),
    GeneratedReportRow(
      name: 'Revenue Summary Report',
      type: 'Financial',
      categoryLabel: 'Revenue',
      reportType: ReportType.revenue,
      supportsPdfDownload: true,
    ),
    GeneratedReportRow(
      name: 'Technician Performance Report',
      type: 'Operational',
      categoryLabel: 'Technicians',
      reportType: ReportType.technicianPerformance,
    ),
    GeneratedReportRow(
      name: 'Service Popularity Report',
      type: 'Operational',
      categoryLabel: 'Services',
      reportType: ReportType.servicePopularity,
    ),
  ];

  String _dateRangeLabel() {
    final format = DateFormat('MMM d, yyyy');
    if (filter.dateFrom != null && filter.dateTo != null) {
      return '${format.format(filter.dateFrom!)} – ${format.format(filter.dateTo!)}';
    }
    if (filter.dateFrom != null) {
      return 'From ${format.format(filter.dateFrom!)}';
    }
    if (filter.dateTo != null) {
      return 'Until ${format.format(filter.dateTo!)}';
    }
    return 'Last 30 Days';
  }

  _GeneratedReportStatus _statusFor(ReportType type) {
    if (state.isLoadingReport && state.activeReport == type) {
      return _GeneratedReportStatus.processing;
    }
    if (state.isReportLoaded(type)) {
      return _GeneratedReportStatus.ready;
    }
    return _GeneratedReportStatus.pending;
  }

  @override
  Widget build(BuildContext context) {
    final readyCount =
        _rows.where((row) => _statusFor(row.reportType) == _GeneratedReportStatus.ready).length;

    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SectionHeader(
              title: 'Generated Reports',
              subtitle: '$readyCount of ${_rows.length} reports ready for this period',
              action: TextButton(
                onPressed: isBusy ? null : () => onView(ReportType.appointments),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryBlue,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('View Archive'),
              ),
            ),
            const SizedBox(height: 14),
            ReportScrollableTable(
              maxHeight: 260,
              minWidth: 760,
              actionsColumnIndex: 4,
              columns: const [
                DataColumn(label: Text('Report Name')),
                DataColumn(label: Text('Type')),
                DataColumn(label: Text('Date Range')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
            rows: _rows.map((row) {
              final status = _statusFor(row.reportType);

              return DataRow(
                cells: [
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            row.reportType.icon,
                            size: 17,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          row.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ReportTableCells.text(row.type),
                  ReportTableCells.text(
                    _dateRangeLabel(),
                    fontWeight: FontWeight.w500,
                  ),
                  DataCell(_GeneratedReportStatusChip(status: status)),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: isBusy ? null : () => onView(row.reportType),
                          icon: const Icon(Icons.visibility_outlined, size: 18),
                          tooltip: 'View report',
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                        ),
                        if (row.supportsPdfDownload)
                          IconButton(
                            onPressed: isBusy
                                ? null
                                : () => onDownload(row.reportType),
                            icon: const Icon(Icons.download_outlined, size: 18),
                            tooltip: 'Download PDF',
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

enum _GeneratedReportStatus {
  ready,
  processing,
  pending,
}

class _GeneratedReportStatusChip extends StatelessWidget {
  const _GeneratedReportStatusChip({required this.status});

  final _GeneratedReportStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case _GeneratedReportStatus.ready:
        return const StatusChip(label: 'Ready', variant: StatusChipVariant.success);
      case _GeneratedReportStatus.processing:
        return const StatusChip(label: 'Processing', variant: StatusChipVariant.warning);
      case _GeneratedReportStatus.pending:
        return const StatusChip(label: 'Not generated', variant: StatusChipVariant.neutral);
    }
  }
}

/// Lightweight view of report loading state for the generated reports table.
class ReportsStateView {
  const ReportsStateView({
    required this.activeReport,
    required this.isLoadingReport,
    required this.hasAppointmentsReport,
    required this.hasRevenueReport,
    required this.hasTechnicianPerformanceReport,
    required this.hasServicePopularityReport,
  });

  final ReportType? activeReport;
  final bool isLoadingReport;
  final bool hasAppointmentsReport;
  final bool hasRevenueReport;
  final bool hasTechnicianPerformanceReport;
  final bool hasServicePopularityReport;

  bool isReportLoaded(ReportType type) {
    switch (type) {
      case ReportType.appointments:
        return hasAppointmentsReport;
      case ReportType.revenue:
        return hasRevenueReport;
      case ReportType.technicianPerformance:
        return hasTechnicianPerformanceReport;
      case ReportType.servicePopularity:
        return hasServicePopularityReport;
    }
  }
}
