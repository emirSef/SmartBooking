import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../core/providers/core_providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../data/reports_repository.dart';
import '../models/report_models.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepository(ref.watch(apiClientProvider));
});

class ReportsState {
  const ReportsState({
    this.filter = const ReportsFilter(),
    this.services = const [],
    this.technicians = const [],
    this.activeReport,
    this.appointmentsReport,
    this.revenueReport,
    this.technicianPerformanceReport,
    this.servicePopularityReport,
    this.isInitializing = false,
    this.isLoadingReport = false,
    this.isDownloadingPdf = false,
    this.isPreparingPrint = false,
    this.errorMessage,
    this.successMessage,
  });

  final ReportsFilter filter;
  final List<ServiceFilterOption> services;
  final List<TechnicianFilterOption> technicians;
  final ReportType? activeReport;
  final AppointmentsReport? appointmentsReport;
  final RevenueReport? revenueReport;
  final TechnicianPerformanceReport? technicianPerformanceReport;
  final ServicePopularityReport? servicePopularityReport;
  final bool isInitializing;
  final bool isLoadingReport;
  final bool isDownloadingPdf;
  final bool isPreparingPrint;
  final String? errorMessage;
  final String? successMessage;

  bool get hasLoadedReport {
    switch (activeReport) {
      case ReportType.appointments:
        return appointmentsReport != null;
      case ReportType.revenue:
        return revenueReport != null;
      case ReportType.technicianPerformance:
        return technicianPerformanceReport != null;
      case ReportType.servicePopularity:
        return servicePopularityReport != null;
      case null:
        return false;
    }
  }

  ReportsState copyWith({
    ReportsFilter? filter,
    List<ServiceFilterOption>? services,
    List<TechnicianFilterOption>? technicians,
    ReportType? activeReport,
    AppointmentsReport? appointmentsReport,
    RevenueReport? revenueReport,
    TechnicianPerformanceReport? technicianPerformanceReport,
    ServicePopularityReport? servicePopularityReport,
    bool? isInitializing,
    bool? isLoadingReport,
    bool? isDownloadingPdf,
    bool? isPreparingPrint,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearActiveReport = false,
    bool clearAppointmentsReport = false,
    bool clearRevenueReport = false,
    bool clearTechnicianPerformanceReport = false,
    bool clearServicePopularityReport = false,
  }) {
    return ReportsState(
      filter: filter ?? this.filter,
      services: services ?? this.services,
      technicians: technicians ?? this.technicians,
      activeReport: clearActiveReport ? null : (activeReport ?? this.activeReport),
      appointmentsReport:
          clearAppointmentsReport ? null : (appointmentsReport ?? this.appointmentsReport),
      revenueReport: clearRevenueReport ? null : (revenueReport ?? this.revenueReport),
      technicianPerformanceReport: clearTechnicianPerformanceReport
          ? null
          : (technicianPerformanceReport ?? this.technicianPerformanceReport),
      servicePopularityReport: clearServicePopularityReport
          ? null
          : (servicePopularityReport ?? this.servicePopularityReport),
      isInitializing: isInitializing ?? this.isInitializing,
      isLoadingReport: isLoadingReport ?? this.isLoadingReport,
      isDownloadingPdf: isDownloadingPdf ?? this.isDownloadingPdf,
      isPreparingPrint: isPreparingPrint ?? this.isPreparingPrint,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class ReportsNotifier extends StateNotifier<ReportsState> {
  ReportsNotifier(this._repository, this._dashboardNotifier)
      : super(ReportsState(filter: ReportsFilter.defaultLast30Days()));

  final ReportsRepository _repository;
  final DashboardNotifier _dashboardNotifier;

  void _logFilter(ReportsFilter filter, {ReportType? reportType}) {
    if (!kDebugMode) {
      return;
    }
    final effective = filter.effectiveFilter;
    debugPrint(
      '[ReportsFilter] dateRange=${effective.dateFrom?.toIso8601String()}..'
      '${effective.dateTo?.toIso8601String()} '
      'reportType=${reportType?.name ?? state.activeReport?.name ?? 'all'} '
      'status=${filter.statusId} serviceId=${filter.serviceId} '
      'technicianId=${filter.technicianId}',
    );
  }

  Future<void> initialize() async {
    if (state.services.isNotEmpty || state.isInitializing) {
      return;
    }

    state = state.copyWith(isInitializing: true, clearError: true);

    try {
      final results = await Future.wait([
        _repository.getServiceOptions(),
        _repository.getTechnicianOptions(),
      ]);

      state = state.copyWith(
        services: results[0] as List<ServiceFilterOption>,
        technicians: results[1] as List<TechnicianFilterOption>,
        isInitializing: false,
      );

      await _reloadDashboard();
    } catch (error) {
      state = state.copyWith(
        isInitializing: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> updateFilter(ReportsFilter filter) async {
    _logFilter(filter);
    final previousType = state.activeReport;
    final hadLoadedReport = state.hasLoadedReport;

    state = state.copyWith(
      filter: filter,
      clearError: true,
      clearSuccess: true,
    );

    await _reloadDashboard();

    if (previousType != null && hadLoadedReport) {
      await viewReport(previousType, showSuccessMessage: false);
    }
  }

  Future<void> clearFilter() async {
    final defaultFilter = ReportsFilter.defaultLast30Days();
    _logFilter(defaultFilter, reportType: null);

    state = state.copyWith(
      filter: defaultFilter,
      clearActiveReport: true,
      clearAppointmentsReport: true,
      clearRevenueReport: true,
      clearTechnicianPerformanceReport: true,
      clearServicePopularityReport: true,
      clearError: true,
      clearSuccess: true,
    );

    await _reloadDashboard();
  }

  void setActiveReportType(ReportType? type) {
    if (kDebugMode) {
      debugPrint('[ReportsFilter] reportType=${type?.name ?? 'all'} (generate/export target)');
    }
    state = state.copyWith(
      activeReport: type,
      clearActiveReport: type == null,
    );
  }

  Future<void> _reloadDashboard() async {
    await _dashboardNotifier.load(
      queryParameters: state.filter.toQueryParameters(),
    );
  }

  Future<void> viewReport(ReportType type, {bool showSuccessMessage = true}) async {
    _logFilter(state.filter, reportType: type);

    state = state.copyWith(
      activeReport: type,
      isLoadingReport: true,
      clearError: true,
      clearSuccess: true,
    );

    try {
      switch (type) {
        case ReportType.appointments:
          final report = await _repository.getAppointmentsReport(state.filter);
          state = state.copyWith(
            appointmentsReport: report,
            isLoadingReport: false,
            successMessage: showSuccessMessage ? 'Appointments report loaded.' : null,
          );
        case ReportType.revenue:
          final report = await _repository.getRevenueReport(state.filter);
          state = state.copyWith(
            revenueReport: report,
            isLoadingReport: false,
            successMessage: showSuccessMessage ? 'Revenue report loaded.' : null,
          );
        case ReportType.technicianPerformance:
          final report = await _repository.getTechnicianPerformanceReport(state.filter);
          state = state.copyWith(
            technicianPerformanceReport: report,
            isLoadingReport: false,
            successMessage:
                showSuccessMessage ? 'Technician performance report loaded.' : null,
          );
        case ReportType.servicePopularity:
          final report = await _repository.getServicePopularityReport(state.filter);
          state = state.copyWith(
            servicePopularityReport: report,
            isLoadingReport: false,
            successMessage: showSuccessMessage ? 'Service popularity report loaded.' : null,
          );
      }
    } catch (error) {
      state = state.copyWith(
        isLoadingReport: false,
        errorMessage: error.toString(),
        clearAppointmentsReport: type == ReportType.appointments,
        clearRevenueReport: type == ReportType.revenue,
        clearTechnicianPerformanceReport: type == ReportType.technicianPerformance,
        clearServicePopularityReport: type == ReportType.servicePopularity,
      );
    }
  }

  Future<void> downloadAppointmentsPdf() async {
    _logFilter(state.filter, reportType: ReportType.appointments);
    await _downloadPdf(
      filePrefix: 'appointments-report',
      dialogTitle: 'Save Appointments Report',
      loader: () => _repository.downloadAppointmentsPdf(state.filter),
      successMessage: 'Appointments PDF saved successfully.',
      errorFallback: 'Failed to download appointments PDF.',
    );
  }

  Future<void> downloadRevenuePdf() async {
    _logFilter(state.filter, reportType: ReportType.revenue);
    await _downloadPdf(
      filePrefix: 'revenue-report',
      dialogTitle: 'Save Revenue Report',
      loader: () => _repository.downloadRevenuePdf(state.filter),
      successMessage: 'Revenue PDF saved successfully.',
      errorFallback: 'Failed to download revenue PDF.',
    );
  }

  Future<void> printAppointmentsPdf() async {
    _logFilter(state.filter, reportType: ReportType.appointments);
    await _printPdf(
      documentName: 'appointments-report',
      loader: () => _repository.downloadAppointmentsPdf(state.filter),
      errorFallback: 'Failed to open appointments PDF for printing.',
    );
  }

  Future<void> printRevenuePdf() async {
    _logFilter(state.filter, reportType: ReportType.revenue);
    await _printPdf(
      documentName: 'revenue-report',
      loader: () => _repository.downloadRevenuePdf(state.filter),
      errorFallback: 'Failed to open revenue PDF for printing.',
    );
  }

  /// Opens the generated PDF in the system print / print-preview dialog using
  /// the `printing` package (works on Windows desktop). This is separate from
  /// the download flow, which still saves a copy to disk.
  Future<void> _printPdf({
    required String documentName,
    required Future<List<int>> Function() loader,
    required String errorFallback,
  }) async {
    state = state.copyWith(
      isPreparingPrint: true,
      clearError: true,
      clearSuccess: true,
    );

    try {
      final bytes = await loader();
      final printed = await Printing.layoutPdf(
        name: documentName,
        onLayout: (_) async => Uint8List.fromList(bytes),
      );

      state = state.copyWith(
        isPreparingPrint: false,
        successMessage: printed ? 'Report sent to printer.' : null,
      );
    } catch (error) {
      state = state.copyWith(
        isPreparingPrint: false,
        errorMessage: error.toString().isNotEmpty ? error.toString() : errorFallback,
      );
    }
  }

  Future<void> _downloadPdf({
    required String filePrefix,
    required String dialogTitle,
    required Future<List<int>> Function() loader,
    required String successMessage,
    required String errorFallback,
  }) async {
    state = state.copyWith(
      isDownloadingPdf: true,
      clearError: true,
      clearSuccess: true,
    );

    try {
      final bytes = await loader();
      final timestamp = DateFormat('yyyyMMddHHmmss').format(DateTime.now());
      final fileName = '$filePrefix-$timestamp.pdf';

      final savedPath = await FilePicker.platform.saveFile(
        dialogTitle: dialogTitle,
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        bytes: Uint8List.fromList(bytes),
      );

      if (savedPath == null) {
        state = state.copyWith(
          isDownloadingPdf: false,
          errorMessage: 'PDF download cancelled.',
        );
        return;
      }

      state = state.copyWith(
        isDownloadingPdf: false,
        successMessage: '$successMessage Saved to $savedPath',
      );
    } catch (error) {
      state = state.copyWith(
        isDownloadingPdf: false,
        errorMessage: error.toString().isNotEmpty ? error.toString() : errorFallback,
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final reportsProvider = StateNotifierProvider<ReportsNotifier, ReportsState>((ref) {
  return ReportsNotifier(
    ref.watch(reportsRepositoryProvider),
    ref.read(dashboardProvider.notifier),
  );
});
