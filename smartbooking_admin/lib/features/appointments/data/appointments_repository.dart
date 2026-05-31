import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/appointment_models.dart';

class AppointmentsRepository {
  AppointmentsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedAppointments> getAppointments(AppointmentsQuery query) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/appointments',
        queryParameters: query.toQueryParameters(),
      );

      return PagedAppointments.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load appointments.');
    }
  }

  Future<AppointmentDetails> getById(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/appointments/$id',
      );

      return AppointmentDetails.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load appointment details.');
    }
  }

  Future<AppointmentDetails> confirm(String id) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments/$id/confirm',
        data: <String, dynamic>{},
      );

      return AppointmentDetails.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to confirm appointment.');
    }
  }

  Future<AppointmentDetails> cancel(String id, String reason) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments/$id/cancel',
        data: {'cancellationReason': reason.trim()},
      );

      return AppointmentDetails.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to cancel appointment.');
    }
  }

  Future<List<AppointmentLookupOption>> getCustomerOptions() async {
    try {
      final response = await _apiClient.get<List<dynamic>>('/api/lookups/customers');
      final items = response.data ?? [];

      return items
          .map((item) => AppointmentLookupOption.fromJson(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load customers.');
    }
  }

  Future<List<AppointmentLookupOption>> getServiceOptions() async {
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
          .map(
            (item) => AppointmentLookupOption(
              id: item['id']?.toString() ?? '',
              name: item['name']?.toString() ?? '',
            ),
          )
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load services.');
    }
  }

  Future<List<AppointmentLookupOption>> getTechnicianOptions() async {
    try {
      final response = await _apiClient.get<List<dynamic>>('/api/lookups/technicians');
      final items = response.data ?? [];

      return items
          .map((item) => AppointmentLookupOption.fromJson(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load technicians.');
    }
  }

  Future<AppointmentDetails> createAppointment(CreateAppointmentFormData data) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments',
        data: data.toJson(),
      );

      return AppointmentDetails.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to create appointment.');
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
