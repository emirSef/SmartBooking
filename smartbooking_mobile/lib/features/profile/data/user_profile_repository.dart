import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';

/// Server-side user profile loaded from GET /api/users/me.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    this.cityId,
    this.cityName,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString(),
      cityId: json['cityId']?.toString(),
      cityName: json['cityName']?.toString(),
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final String? cityId;
  final String? cityName;

  String get fullName => '$firstName $lastName'.trim();
}

class UserProfileRepository {
  UserProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<UserProfile> getMe() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>('/api/users/me');
      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }
      return UserProfile.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load profile.');
    }
  }

  Future<UserProfile> updateMe({
    required String firstName,
    required String lastName,
    String? phoneNumber,
    String? cityId,
  }) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/api/users/me',
        data: {
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'phoneNumber': phoneNumber?.trim().isEmpty ?? true ? null : phoneNumber!.trim(),
          'cityId': cityId,
        },
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }
      return UserProfile.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to update profile.');
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    try {
      await _apiClient.post<void>(
        '/api/auth/change-password',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
          'confirmNewPassword': confirmNewPassword,
        },
      );
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to change password.');
    }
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

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        'Unable to reach the API. Check that SmartBooking is running.',
        statusCode: response?.statusCode,
      );
    }

    return ApiException(fallback, statusCode: response?.statusCode);
  }
}
