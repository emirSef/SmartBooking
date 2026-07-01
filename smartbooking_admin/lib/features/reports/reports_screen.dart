import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/status_views.dart';
import '../dashboard/models/dashboard_models.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'models/report_models.dart';
import 'providers/reports_provider.dart';
import 'widgets/generated_reports_table.dart';
import 'widgets/report_data_panel.dart';
import 'widgets/reports_appointments_chart.dart';
import 'widgets/reports_filters.dart';
import 'widgets/reports_insights_panel.dart';
import 'widgets/reports_kpi_row.dart';
import 'widgets/reports_revenue_by_type.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(reportsProvider.notifier).initialize());
  }

  void _exportPdf(ReportsState state, ReportsNotifier notifier) {
    switch (state.activeReport) {
      case ReportType.revenue:
        notifier.downloadRevenuePdf();
      case ReportType.appointments:
      case ReportType.technicianPerformance:
      case ReportType.servicePopularity:
      case null:
        notifier.downloadAppointmentsPdf();
    }
  }

  void _printPdf(ReportsState state, ReportsNotifier notifier) {
    switch (state.activeReport) {
      case ReportType.revenue:
        notifier.printRevenuePdf();
      case ReportType.appointments:
      case ReportType.technicianPerformance:
      case ReportType.servicePopularity:
      case null:
        notifier.printAppointmentsPdf();
    }
  }

  void _generateReport(ReportsNotifier notifier, ReportsState state) {
    final type = state.activeReport ?? ReportType.appointments;
    notifier.viewReport(type);
  }

  void _downloadReport(ReportType type, ReportsNotifier notifier) {
    switch (type) {
      case ReportType.appointments:
        notifier.downloadAppointmentsPdf();
      case ReportType.revenue:
        notifier.downloadRevenuePdf();
      case ReportType.technicianPerformance:
      case ReportType.servicePopularity:
        notifier.viewReport(type);
    }
  }

  String _periodLabel(ReportsFilter filter) {
    final effective = filter.effectiveFilter;
    final format = DateFormat('MMM d');
    if (effective.dateFrom != null && effective.dateTo != null) {
      return '${format.format(effective.dateFrom!)} – ${format.format(effective.dateTo!)}';
    }
    return 'Last 30 Days';
  }

  String? _selectedServiceName(ReportsState state) {
    final serviceId = state.filter.serviceId;
    if (serviceId == null) {
      return null;
    }
    for (final service in state.services) {
      if (service.id == serviceId) {
        return service.name;
      }
    }
    return null;
  }

  String? _selectedTechnicianName(ReportsState state) {
    final technicianId = state.filter.technicianId;
    if (technicianId == null) {
      return null;
    }
    for (final technician in state.technicians) {
      if (technician.id == technicianId) {
        return technician.name;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ReportsState>(reportsProvider, (previous, next) {
      if (next.successMessage != null &&
          next.successMessage != previous?.successMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            backgroundColor: const Color(0xFF047857),
          ),
        );
        ref.read(reportsProvider.notifier).clearMessages();
      } else if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
        ref.read(reportsProvider.notifier).clearMessages();
      }
    });

    final state = ref.watch(reportsProvider);
    final notifier = ref.read(reportsProvider.notifier);
    final dashboardState = ref.watch(dashboardProvider);
    final isBusy =
        state.isLoadingReport || state.isDownloadingPdf || state.isPreparingPrint;

    if (state.isInitializing && state.services.isEmpty) {
      return const AdminPageLayout(
        child: LoadingView(message: 'Loading report filters...'),
      );
    }

    final dashboardData = dashboardState.data;
    final hasDashboardData = dashboardData != null;
    final isDashboardEmpty = hasDashboardData &&
        dashboardData.summary.totalAppointments == 0 &&
        dashboardData.appointmentsByDay.isEmpty &&
        dashboardData.revenueByService.isEmpty;
    final stateView = ReportsStateView(
      activeReport: state.activeReport,
      isLoadingReport: state.isLoadingReport,
      hasAppointmentsReport: state.appointmentsReport != null,
      hasRevenueReport: state.revenueReport != null,
      hasTechnicianPerformanceReport: state.technicianPerformanceReport != null,
      hasServicePopularityReport: state.servicePopularityReport != null,
    );

    return AdminPageLayout(
      scrollable: true,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ReportsPageHeader(
                isBusy: isBusy,
                onExportPdf: () => _exportPdf(state, notifier),
                onPrintPdf: () => _printPdf(state, notifier),
                onGenerateReport: () => _generateReport(notifier, state),
              ),
              const SizedBox(height: 20),
              ReportsFilters(
                filter: state.filter,
                services: state.services,
                technicians: state.technicians,
                activeReportType: state.activeReport,
                onFilterChanged: notifier.updateFilter,
                onReportTypeChanged: notifier.setActiveReportType,
                onClear: notifier.clearFilter,
              ),
              const SizedBox(height: 20),
              if (dashboardState.errorMessage != null && dashboardData == null)
                ErrorView(
                  message: dashboardState.errorMessage!,
                  onRetry: () => notifier.updateFilter(state.filter),
                )
              else if (dashboardData != null)
                ReportsKpiRow(summary: dashboardData.summary)
              else if (dashboardState.isLoading)
                const _KpiLoadingPlaceholder()
              else
                const SizedBox.shrink(),
              if (hasDashboardData || dashboardState.isLoading) ...[
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final data = dashboardData;
                    final insightsPanel = ReportsInsightsPanel(
                      summary: data?.summary ?? const DashboardSummaryFallback().value,
                      topServices: data?.topServices ?? const [],
                      revenueByService: data?.revenueByService ?? const [],
                      technicianPerformanceReport: state.technicianPerformanceReport,
                      appointmentsReport: state.appointmentsReport,
                      isLoading: dashboardState.isLoading && data == null,
                      isEmpty: data != null && isDashboardEmpty,
                      selectedServiceName: _selectedServiceName(state),
                      selectedTechnicianName: _selectedTechnicianName(state),
                    );

                    if (constraints.maxWidth >= 1100) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ReportsAppointmentsChart(
                                  items: data?.appointmentsByDay ?? const [],
                                ),
                                const SizedBox(height: 20),
                                ReportsRevenueByType(
                                  items: data?.revenueByService ?? const [],
                                  periodLabel: _periodLabel(state.filter),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          SizedBox(width: 340, child: insightsPanel),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ReportsAppointmentsChart(
                          items: data?.appointmentsByDay ?? const [],
                        ),
                        const SizedBox(height: 20),
                        ReportsRevenueByType(
                          items: data?.revenueByService ?? const [],
                          periodLabel: _periodLabel(state.filter),
                        ),
                        const SizedBox(height: 20),
                        insightsPanel,
                      ],
                    );
                  },
                ),
              ],
              if (state.activeReport != null && state.hasLoadedReport) ...[
                const SizedBox(height: 20),
                ReportDataPanel(
                  type: state.activeReport!,
                  appointmentsReport: state.appointmentsReport,
                  revenueReport: state.revenueReport,
                  technicianPerformanceReport: state.technicianPerformanceReport,
                  servicePopularityReport: state.servicePopularityReport,
                ),
              ] else if (state.isLoadingReport) ...[
                const SizedBox(height: 20),
                const SizedBox(
                  width: double.infinity,
                  child: AppCard(
                    padding: EdgeInsets.all(32),
                    child: LoadingView(message: 'Loading report data...'),
                  ),
                ),
              ] else if (state.activeReport != null &&
                  state.errorMessage != null &&
                  !state.hasLoadedReport) ...[
                const SizedBox(height: 20),
                ErrorView(
                  message: state.errorMessage!,
                  onRetry: () => notifier.viewReport(state.activeReport!),
                ),
              ],
              const SizedBox(height: 20),
              GeneratedReportsTable(
                filter: state.filter,
                state: stateView,
                isBusy: isBusy,
                onView: notifier.viewReport,
                onDownload: (type) => _downloadReport(type, notifier),
              ),
            ],
          ),
          if (state.isDownloadingPdf || state.isPreparingPrint)
            Positioned(
              top: 0,
              right: 0,
              child: AppCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    Text(state.isPreparingPrint ? 'Preparing print...' : 'Saving PDF...'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReportsPageHeader extends StatelessWidget {
  const _ReportsPageHeader({
    required this.isBusy,
    required this.onExportPdf,
    required this.onPrintPdf,
    required this.onGenerateReport,
  });

  final bool isBusy;
  final VoidCallback onExportPdf;
  final VoidCallback onPrintPdf;
  final VoidCallback onGenerateReport;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reports & Analytics',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 32,
                      letterSpacing: -0.8,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Generate reports and review service performance.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMuted,
                      fontSize: 15,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: isBusy ? null : onExportPdf,
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('Export PDF'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryBlue,
                  side: const BorderSide(color: AppTheme.primaryBlue),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                  minimumSize: const Size(0, 44),
                ),
              ),
              OutlinedButton.icon(
                onPressed: isBusy ? null : onPrintPdf,
                icon: const Icon(Icons.print_outlined, size: 18),
                label: const Text('Print PDF'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryBlue,
                  side: const BorderSide(color: AppTheme.primaryBlue),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                  minimumSize: const Size(0, 44),
                ),
              ),
              FilledButton.icon(
                onPressed: isBusy ? null : onGenerateReport,
                icon: const Icon(Icons.assessment_outlined, size: 18),
                label: const Text('Generate Report'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                  minimumSize: const Size(0, 44),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiLoadingPlaceholder extends StatelessWidget {
  const _KpiLoadingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth >= 900
            ? (constraints.maxWidth - 32) / 3
            : constraints.maxWidth;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: List.generate(
            5,
            (_) => SizedBox(
              width: cardWidth,
              height: 120,
              child: const AppCard(
                padding: EdgeInsets.all(18),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Fallback summary when dashboard data is unavailable for insights only.
class DashboardSummaryFallback {
  const DashboardSummaryFallback();

  DashboardSummary get value => const DashboardSummary(
        totalAppointments: 0,
        pendingAppointments: 0,
        confirmedAppointments: 0,
        completedAppointments: 0,
        cancelledAppointments: 0,
        totalRevenue: 0,
        paidAppointmentsCount: 0,
        activeServicesCount: 0,
        activeTechniciansCount: 0,
        averageCustomerRating: null,
      );
}
