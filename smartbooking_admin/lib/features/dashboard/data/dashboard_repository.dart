import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/dashboard_models.dart';

class DashboardRepository {
  DashboardRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<DashboardData> loadDashboard() async {
    try {
      final results = await Future.wait([
        _apiClient.get<Map<String, dynamic>>('/api/dashboard/summary'),
        _apiClient.get<List<dynamic>>('/api/dashboard/appointments-by-day'),
        _apiClient.get<List<dynamic>>('/api/dashboard/revenue-by-service'),
        _apiClient.get<List<dynamic>>('/api/dashboard/top-services'),
      ]);

      final summaryResponse = results[0] as Response<Map<String, dynamic>>;
      final byDayResponse = results[1] as Response<List<dynamic>>;
      final revenueResponse = results[2] as Response<List<dynamic>>;
      final topServicesResponse = results[3] as Response<List<dynamic>>;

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
}
