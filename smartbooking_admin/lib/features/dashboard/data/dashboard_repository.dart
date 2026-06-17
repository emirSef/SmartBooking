import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/dashboard_models.dart';

class DashboardRepository {
  DashboardRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<DashboardData> loadDashboard({Map<String, dynamic>? queryParameters}) async {
    final params = queryParameters ?? const {};
    _logApiRequest('/api/dashboard/*', params);

    try {
      final results = await Future.wait([
        _apiClient.get<Map<String, dynamic>>('/api/dashboard/summary', queryParameters: params),
        _apiClient.get<List<dynamic>>('/api/dashboard/appointments-by-day', queryParameters: params),
        _apiClient.get<List<dynamic>>('/api/dashboard/revenue-by-service', queryParameters: params),
        _apiClient.get<List<dynamic>>('/api/dashboard/top-services', queryParameters: params),
      ]);

      final summaryResponse = results[0] as Response<Map<String, dynamic>>;
      final byDayResponse = results[1] as Response<List<dynamic>>;
      final revenueResponse = results[2] as Response<List<dynamic>>;
      final topServicesResponse = results[3] as Response<List<dynamic>>;

      if (kDebugMode) {
        debugPrint(
          '[ReportsAPI] dashboard summary keys=${(summaryResponse.data ?? {}).keys.toList()}',
        );
        debugPrint(
          '[ReportsAPI] dashboard appointmentsByDay=${(byDayResponse.data ?? []).length}',
        );
      }

      return DashboardData(
        summary: DashboardSummary.fromJson(summaryResponse.data ?? {}),
        appointmentsByDay: (byDayResponse.data ?? [])
            .map((item) => AppointmentsByDay.fromJson(item as Map<String, dynamic>))
            .toList(),
        revenueByService: (revenueResponse.data ?? [])
            .map((item) => RevenueByService.fromJson(item as Map<String, dynamic>))
            .toList(),
        topServices: (topServicesResponse.data ?? [])
            .map((item) => TopService.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (error) {
      final response = error.response;
      final data = response?.data;
      if (data is Map<String, dynamic>) {
        final title = data['title']?.toString();
        if (title != null && title.isNotEmpty) {
          throw ApiException(title, statusCode: response?.statusCode);
        }
      }
      throw ApiException(
        'Failed to load dashboard data.',
        statusCode: response?.statusCode,
      );
    }
  }

  void _logApiRequest(String path, Map<String, dynamic> params) {
    if (!kDebugMode) {
      return;
    }
    final query = params.entries.map((e) => '${e.key}=${e.value}').join('&');
    debugPrint('[ReportsAPI] GET $path${query.isEmpty ? '' : '?$query'}');
  }
}
