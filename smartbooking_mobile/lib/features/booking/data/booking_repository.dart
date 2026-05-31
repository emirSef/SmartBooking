import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/booking_models.dart';

class BookingRepository {
  BookingRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<CreatedAppointment> createAppointment(CreateAppointmentRequest request) async {
    final body = request.toJson();

    try {
      if (kDebugMode) {
        debugPrint('[BookingAPI] POST /api/appointments body=$body');
      }

      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments',
        data: body,
      );

      if (kDebugMode) {
        debugPrint('[BookingAPI] status=${response.statusCode} body=${response.data}');
      }

      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }

      return CreatedAppointment.fromJson(data);
    } on DioException catch (error) {
      _logBookingError(body: body, error: error);
      throw _mapDioError(error, fallback: 'Failed to create appointment.');
    }
  }

  void _logBookingError({
    required Map<String, dynamic> body,
    required DioException error,
  }) {
    if (!kDebugMode) {
      return;
    }

    debugPrint('[BookingAPI] ERROR POST /api/appointments body=$body');
    debugPrint('[BookingAPI] status=${error.response?.statusCode} type=${error.type}');
    debugPrint('[BookingAPI] response=${error.response?.data}');
    debugPrint('[BookingAPI] message=${error.message}');
  }

  ApiException _mapDioError(DioException error, {required String fallback}) {
    final response = error.response;
    final data = response?.data;

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final title = map['title']?.toString() ?? map['Title']?.toString();
      if (title != null && title.isNotEmpty) {
        return ApiException(title, statusCode: response?.statusCode);
      }
    }

    if (response?.statusCode == 401) {
      return ApiException('Please sign in again to book an appointment.', statusCode: 401);
    }

    if (response?.statusCode == 403) {
      return ApiException('You are not allowed to create this appointment.', statusCode: 403);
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
