import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../technicians/models/technician_models.dart';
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

  Future<AppointmentDetails> start(String id) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments/$id/start',
        data: <String, dynamic>{},
      );

      return AppointmentDetails.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapTechnicianActionError(
        error,
        fallback: 'Failed to start appointment.',
        isStart: true,
      );
    }
  }

  Future<AppointmentDetails> complete(String id) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments/$id/complete',
        data: <String, dynamic>{},
      );

      return AppointmentDetails.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapTechnicianActionError(
        error,
        fallback: 'Failed to complete appointment.',
        isStart: false,
      );
    }
  }

  Future<AppointmentDetails> confirm(String id, {required String technicianId}) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments/$id/confirm',
        data: {'technicianId': technicianId},
      );

      return AppointmentDetails.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapAssignmentError(error, fallback: 'Failed to confirm appointment.');
    }
  }

  Future<AppointmentDetails> assignTechnician({
    required String appointmentId,
    required String technicianId,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/appointments/$appointmentId/assign-technician',
        data: {'technicianId': technicianId},
      );

      return AppointmentDetails.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapAssignmentError(error, fallback: 'Failed to assign technician.');
    }
  }

  Future<List<TechnicianListItem>> getActiveTechnicians() async {
    try {
      if (kDebugMode) {
        debugPrint('[TechnicianPicker] loading technicians from /api/technicians');
      }

      final response = await _apiClient.get<dynamic>(
        '/api/technicians',
        queryParameters: const {
          'page': 1,
          'pageSize': 100,
          'isActive': true,
        },
      );

      final data = response.data;
      List<dynamic> rawItems;
      if (data is List) {
        rawItems = data;
        if (kDebugMode) {
          debugPrint('[TechnicianPicker] response shape: List (${rawItems.length})');
        }
      } else if (data is Map<String, dynamic>) {
        rawItems = (data['items'] as List<dynamic>?) ??
            (data['data'] as List<dynamic>?) ??
            const [];
        if (kDebugMode) {
          debugPrint(
            '[TechnicianPicker] response shape: paginated map (items=${rawItems.length})',
          );
        }
      } else {
        rawItems = const [];
        if (kDebugMode) {
          debugPrint('[TechnicianPicker] response shape: unknown (${data.runtimeType})');
        }
      }

      final technicians = rawItems
          .whereType<Map<String, dynamic>>()
          .map(TechnicianListItem.fromJson)
          .toList()
        ..sort((a, b) => a.fullName.compareTo(b.fullName));

      if (kDebugMode) {
        debugPrint('[TechnicianPicker] total technicians: ${technicians.length}');
      }

      return technicians;
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load technicians.');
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

  Future<AppointmentDetails> refundPayment({
    required String paymentId,
    required bool useStripe,
    String? reason,
  }) async {
    try {
      final path = useStripe
          ? '/api/payments/$paymentId/stripe/refund'
          : '/api/payments/$paymentId/refund';
      final response = await _apiClient.post<Map<String, dynamic>>(
        path,
        data: reason == null || reason.trim().isEmpty
            ? null
            : {'reason': reason.trim()},
      );

      final payment = response.data ?? {};
      final appointmentId = payment['appointmentId']?.toString();
      if (appointmentId == null || appointmentId.isEmpty) {
        throw ApiException('Refund succeeded but appointment id was missing.');
      }

      return getById(appointmentId);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to refund payment.');
    }
  }

  ApiException _mapAssignmentError(DioException error, {required String fallback}) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final title = _readErrorTitle(response?.data);

    if (statusCode == 401) {
      return ApiException(
        'Session expired. Please sign in again.',
        statusCode: statusCode,
      );
    }

    if (title != null) {
      return ApiException(
        _friendlyAssignmentMessage(title),
        statusCode: statusCode,
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        'Unable to reach the API. Check that SmartBooking is running.',
        statusCode: statusCode,
      );
    }

    return ApiException(fallback, statusCode: statusCode);
  }

  String _friendlyAssignmentMessage(String title) {
    final lower = title.toLowerCase();

    if (lower.contains('technician is required') ||
        lower.contains('must be assigned before')) {
      return 'Technician is required.';
    }
    if (lower.contains('does not offer') || lower.contains('does not support')) {
      return 'Technician does not support this service.';
    }
    if (lower.contains('not available') || lower.contains('overlapping')) {
      return 'Technician is not available for this slot.';
    }
    if (lower.contains('completed or cancelled')) {
      return 'Appointment already completed/cancelled.';
    }
    if (lower.contains('not active')) {
      return 'Technician is not active.';
    }

    return title;
  }

  ApiException _mapTechnicianActionError(
    DioException error, {
    required String fallback,
    required bool isStart,
  }) {
    final response = error.response;
    final statusCode = response?.statusCode;

    if (statusCode == 401) {
      return ApiException(
        'Session expired. Please sign in again.',
        statusCode: statusCode,
      );
    }

    final title = _readErrorTitle(response?.data);
    if (title != null) {
      final lower = title.toLowerCase();
      if (lower.contains('assigned to you')) {
        return ApiException(
          'Not assigned to this technician.',
          statusCode: statusCode,
        );
      }
      if (lower.contains('invalid status transition')) {
        return ApiException(
          isStart
              ? 'Appointment cannot be started from current status.'
              : 'Appointment cannot be completed from current status.',
          statusCode: statusCode,
        );
      }
      return ApiException(title, statusCode: statusCode);
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        'Unable to reach the API. Check that SmartBooking is running.',
        statusCode: statusCode,
      );
    }

    return ApiException(fallback, statusCode: statusCode);
  }

  String? _readErrorTitle(Object? data) {
    if (data is Map<String, dynamic>) {
      final title = data['title']?.toString();
      if (title != null && title.isNotEmpty) {
        return title;
      }
    }
    return null;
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
