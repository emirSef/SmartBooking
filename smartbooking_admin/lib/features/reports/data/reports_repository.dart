import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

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
      final response = await _apiClient.get<List<dynamic>>('/api/lookups/technicians');

      final items = response.data ?? [];
      final options = items
          .map((item) => TechnicianFilterOption.fromJson(item as Map<String, dynamic>))
          .where((option) => option.id.isNotEmpty && option.name.isNotEmpty)
          .toList();

      options.sort((a, b) => a.name.compareTo(b.name));
      return options;
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load technicians for filters.');
    }
  }

  Future<AppointmentsReport> getAppointmentsReport(ReportsFilter filter) async {
    return _getReport(
      path: '/api/reports/appointments',
      filter: filter,
      parser: AppointmentsReport.fromJson,
      fallback: 'Failed to load appointments report.',
    );
  }

  Future<RevenueReport> getRevenueReport(ReportsFilter filter) async {
    return _getReport(
      path: '/api/reports/revenue',
      filter: filter,
      parser: RevenueReport.fromJson,
      fallback: 'Failed to load revenue report.',
    );
  }

  Future<TechnicianPerformanceReport> getTechnicianPerformanceReport(
    ReportsFilter filter,
  ) async {
    return _getReport(
      path: '/api/reports/technician-performance',
      filter: filter,
      parser: TechnicianPerformanceReport.fromJson,
      fallback: 'Failed to load technician performance report.',
    );
  }

  Future<ServicePopularityReport> getServicePopularityReport(ReportsFilter filter) async {
    return _getReport(
      path: '/api/reports/service-popularity',
      filter: filter,
      parser: ServicePopularityReport.fromJson,
      fallback: 'Failed to load service popularity report.',
    );
  }

  Future<T> _getReport<T>({
    required String path,
    required ReportsFilter filter,
    required T Function(Map<String, dynamic>) parser,
    required String fallback,
  }) async {
    try {
      final params = filter.toQueryParameters();
      _logApiRequest(path, params);

      final response = await _apiClient.get<Map<String, dynamic>>(
        path,
        queryParameters: params,
      );

      _logApiResponse(path, response.data);
      return parser(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: fallback);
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
      _logApiRequest(path, params);

      final response = await _apiClient.getBytes(path, queryParameters: params);
      final bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        throw ApiException('The PDF file returned by the server was empty.');
      }

      if (kDebugMode) {
        debugPrint('[ReportsAPI] PDF bytes=${bytes.length} path=$path');
      }

      return bytes;
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: fallback);
    }
  }

  void _logApiRequest(String path, Map<String, dynamic> params) {
    if (!kDebugMode) {
      return;
    }
    final query = params.entries.map((e) => '${e.key}=${e.value}').join('&');
    debugPrint('[ReportsAPI] GET $path${query.isEmpty ? '' : '?$query'}');
  }

  void _logApiResponse(String path, Object? data) {
    if (!kDebugMode) {
      return;
    }
    if (data is Map) {
      debugPrint('[ReportsAPI] response shape=Map keys=${data.keys.toList()} path=$path');
    } else if (data is List) {
      debugPrint('[ReportsAPI] response shape=List length=${data.length} path=$path');
    } else {
      debugPrint('[ReportsAPI] response shape=${data.runtimeType} path=$path');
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
