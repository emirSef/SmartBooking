import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_config.dart';
import '../../../core/api/api_exception.dart';
import '../models/booking_models.dart';

class BookingsRepository {
  BookingsRepository(this._apiClient);

  final ApiClient _apiClient;

  static const cancelReason = 'Cancelled by customer from mobile app';

  Future<List<BookingAppointment>> getMyAppointments() async {
    const queryParameters = {
      'page': 1,
      'pageSize': 100,
    };

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/appointments',
        queryParameters: queryParameters,
      );

      _logBookingsResponse(
        queryParameters: queryParameters,
        statusCode: response.statusCode,
        data: response.data,
      );

      return parseBookingAppointments(response.data);
    } on DioException catch (error) {
      _logBookingsError(queryParameters: queryParameters, error: error);
      throw _mapDioError(error, fallback: 'Failed to load bookings.');
    } catch (error, stackTrace) {
      debugPrint('[BookingsAPI] Unexpected error: $error');
      debugPrint('[BookingsAPI] $stackTrace');
      throw ApiException('Failed to load bookings.');
    }
  }

  Future<BookingAppointment> getById(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/appointments/$id',
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Appointment not found.');
      }

      return BookingAppointment.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load appointment details.');
    }
  }

  Future<void> submitReview(
    String appointmentId, {
    required int rating,
    String? comment,
  }) async {
    try {
      await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments/$appointmentId/review',
        data: {
          'rating': rating,
          if (comment != null && comment.trim().isNotEmpty) 'comment': comment.trim(),
        },
      );
    } on DioException catch (error) {
      _logBookingsError(
        queryParameters: {'appointmentId': appointmentId},
        error: error,
      );
      throw _mapDioError(error, fallback: 'Failed to submit review.');
    }
  }

  Future<BookingAppointment> cancelAppointment(String id) async {
    try {
      if (kDebugMode) {
        debugPrint('[BookingsAPI] POST /api/appointments/$id/cancel reason=$cancelReason');
      }

      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments/$id/cancel',
        data: {'cancellationReason': cancelReason},
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }

      return BookingAppointment.fromJson(data);
    } on DioException catch (error) {
      _logBookingsError(
        queryParameters: {'appointmentId': id},
        error: error,
      );
      throw _mapDioError(error, fallback: 'Failed to cancel appointment.');
    }
  }

  void _logBookingsResponse({
    required Map<String, dynamic> queryParameters,
    required int? statusCode,
    required Map<String, dynamic>? data,
  }) {
    if (!kDebugMode) {
      return;
    }

    final uri = Uri.parse(ApiConfig.baseUrl).replace(
      path: '/api/appointments',
      queryParameters: queryParameters.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );

    debugPrint('[BookingsAPI] GET $uri');
    debugPrint('[BookingsAPI] status=$statusCode shape=${describeBookingsResponseShape(data)}');
  }

  void _logBookingsError({
    required Map<String, dynamic> queryParameters,
    required DioException error,
  }) {
    if (!kDebugMode) {
      return;
    }

    debugPrint('[BookingsAPI] ERROR ${error.requestOptions.method} ${error.requestOptions.uri}');
    debugPrint('[BookingsAPI] status=${error.response?.statusCode} type=${error.type}');
    debugPrint('[BookingsAPI] response shape=${describeBookingsResponseShape(error.response?.data)}');
    debugPrint('[BookingsAPI] parsed=${_mapDioError(error, fallback: 'Failed to load bookings.').message}');
  }

  ApiException _mapDioError(DioException error, {required String fallback}) {
    final response = error.response;
    final data = response?.data;

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final detail = map['detail']?.toString() ?? map['Detail']?.toString();
      if (detail != null && detail.isNotEmpty) {
        return ApiException(detail, statusCode: response?.statusCode);
      }
      final title = map['title']?.toString() ?? map['Title']?.toString();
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
