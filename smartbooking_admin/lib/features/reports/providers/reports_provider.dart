import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/core_providers.dart';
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
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class ReportsNotifier extends StateNotifier<ReportsState> {
  ReportsNotifier(this._repository) : super(const ReportsState());

  final ReportsRepository _repository;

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
    } catch (error) {
      state = state.copyWith(
        isInitializing: false,
        errorMessage: error.toString(),
      );
    }
  }

  void updateFilter(ReportsFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void clearFilter() {
    state = state.copyWith(filter: const ReportsFilter());
  }

  void setActiveReportType(ReportType? type) {
    state = state.copyWith(
      activeReport: type,
      clearActiveReport: type == null,
    );
  }

  Future<void> viewReport(ReportType type) async {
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
            successMessage: 'Appointments report loaded.',
          );
        case ReportType.revenue:
          final report = await _repository.getRevenueReport(state.filter);
          state = state.copyWith(
            revenueReport: report,
            isLoadingReport: false,
            successMessage: 'Revenue report loaded.',
          );
        case ReportType.technicianPerformance:
          final report = await _repository.getTechnicianPerformanceReport(state.filter);
          state = state.copyWith(
            technicianPerformanceReport: report,
            isLoadingReport: false,
            successMessage: 'Technician performance report loaded.',
          );
        case ReportType.servicePopularity:
          final report = await _repository.getServicePopularityReport(state.filter);
          state = state.copyWith(
            servicePopularityReport: report,
            isLoadingReport: false,
            successMessage: 'Service popularity report loaded.',
          );
      }
    } catch (error) {
      state = state.copyWith(
        isLoadingReport: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> downloadAppointmentsPdf() async {
    await _downloadPdf(
      filePrefix: 'appointments-report',
      dialogTitle: 'Save Appointments Report',
      loader: () => _repository.downloadAppointmentsPdf(state.filter),
      successMessage: 'Appointments PDF saved successfully.',
      errorFallback: 'Failed to download appointments PDF.',
    );
  }

  Future<void> downloadRevenuePdf() async {
    await _downloadPdf(
      filePrefix: 'revenue-report',
      dialogTitle: 'Save Revenue Report',
      loader: () => _repository.downloadRevenuePdf(state.filter),
      successMessage: 'Revenue PDF saved successfully.',
      errorFallback: 'Failed to download revenue PDF.',
    );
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
  return ReportsNotifier(ref.watch(reportsRepositoryProvider));
});
