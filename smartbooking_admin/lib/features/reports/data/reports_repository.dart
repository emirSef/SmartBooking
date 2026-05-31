import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/report_models.dart';

class ReportsRepository {
  ReportsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ServiceFilterOption>> getServiceOptions() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/services',
        queryParameters: const {
          'page': 1,
          'pageSize': 100,
          'isActive': true,
        },
      );

      final items = response.data?['items'] as List<dynamic>? ?? [];
      return items
          .map((item) => ServiceFilterOption.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load services for filters.');
    }
  }

  Future<List<TechnicianFilterOption>> getTechnicianOptions() async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/api/dashboard/technician-performance',
      );

      final items = response.data ?? [];
      final options = items
          .map((item) => TechnicianFilterOption.fromJson(item as Map<String, dynamic>))
          .where((option) => option.id.isNotEmpty)
          .toList();

      options.sort((a, b) => a.name.compareTo(b.name));
      return options;
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load technicians for filters.');
    }
  }

  Future<AppointmentsReport> getAppointmentsReport(ReportsFilter filter) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/reports/appointments',
        queryParameters: filter.toQueryParameters(),
      );

      return AppointmentsReport.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load appointments report.');
    }
  }

  Future<RevenueReport> getRevenueReport(ReportsFilter filter) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/reports/revenue',
        queryParameters: filter.toQueryParameters(),
      );

      return RevenueReport.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load revenue report.');
    }
  }

  Future<TechnicianPerformanceReport> getTechnicianPerformanceReport(
    ReportsFilter filter,
  ) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/reports/technician-performance',
        queryParameters: filter.toQueryParameters(),
      );

      return TechnicianPerformanceReport.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load technician performance report.');
    }
  }

  Future<ServicePopularityReport> getServicePopularityReport(ReportsFilter filter) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/reports/service-popularity',
        queryParameters: filter.toQueryParameters(),
      );

      return ServicePopularityReport.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load service popularity report.');
    }
  }

  Future<List<int>> downloadAppointmentsPdf(ReportsFilter filter) async {
    return _downloadPdf(
      '/api/reports/appointments',
      filter,
      fallback: 'Failed to download appointments PDF.',
    );
  }

  Future<List<int>> downloadRevenuePdf(ReportsFilter filter) async {
    return _downloadPdf(
      '/api/reports/revenue',
      filter,
      fallback: 'Failed to download revenue PDF.',
    );
  }

  Future<List<int>> _downloadPdf(
    String path,
    ReportsFilter filter, {
    required String fallback,
  }) async {
    try {
      final params = filter.toQueryParameters();
      params['format'] = 'pdf';

      final response = await _apiClient.getBytes(path, queryParameters: params);
      final bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        throw ApiException('The PDF file returned by the server was empty.');
      }

      return bytes;
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: fallback);
    }
  }

  ApiException _mapDioError(DioException error, {required String fallback}) {
    final response = error.response;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      final title = data['title']?.toString();
      if (title != null && title.isNotEmpty) {
        return ApiException(title, statusCode: response?.statusCode);
      }
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        'Unable to reach the API. Check that SmartBooking is running.',
        statusCode: response?.statusCode,
      );
    }

    return ApiException(fallback, statusCode: response?.statusCode);
  }
}
