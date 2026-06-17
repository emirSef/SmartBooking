import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/notification_models.dart';

class NotificationsRepository {
  NotificationsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedNotifications> getNotifications(NotificationsQuery query) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/notifications',
        queryParameters: query.toQueryParameters(),
      );

      return PagedNotifications.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load notifications.');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _apiClient.post<Map<String, dynamic>>(
        '/api/notifications/$notificationId/mark-read',
      );
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to mark notification as read.');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _apiClient.post<Map<String, dynamic>>('/api/notifications/mark-all-read');
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to mark notifications as read.');
    }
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
