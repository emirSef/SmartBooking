import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/user_models.dart';

class UsersRepository {
  UsersRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedUsers> getUsers(UsersQuery query) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/users',
        queryParameters: query.toQueryParameters(),
      );

      return PagedUsers.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load users.');
    }
  }

  Future<AdminUserItem> updateUser(String id, UserFormData data) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/api/users/$id',
        data: data.toJson(),
      );

      return AdminUserItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to update user.');
    }
  }

  Future<AdminUserItem> activateUser(String id) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>('/api/users/$id/activate');
      return AdminUserItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to activate user.');
    }
  }

  Future<AdminUserItem> deactivateUser(String id) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>('/api/users/$id/deactivate');
      return AdminUserItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to deactivate user.');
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
