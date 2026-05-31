import 'package:dio/dio.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../storage/token_storage.dart';
import 'auth_session.dart';

class AuthRepository {
  AuthRepository(this._apiClient, this._tokenStorage);

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<AuthSession?> loadStoredSession() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    final name = await _tokenStorage.readUserName();
    final email = await _tokenStorage.readUserEmail();

    return AuthSession(
      accessToken: token,
      fullName: name ?? 'Admin',
      email: email ?? '',
      roles: const ['Admin'],
    );
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }

      final user = data['user'] as Map<String, dynamic>? ?? {};
      final roles = (user['roles'] as List<dynamic>? ?? [])
          .map((role) => role.toString())
          .toList();
      final token = data['accessToken']?.toString() ?? '';
      final firstName = user['firstName']?.toString() ?? '';
      final lastName = user['lastName']?.toString() ?? '';
      final userEmail = user['email']?.toString() ?? email.trim();
      final fullName = '$firstName $lastName'.trim();

      if (token.isEmpty) {
        throw ApiException('Login response did not include an access token.');
      }

      if (!roles.contains('Admin')) {
        throw ApiException('Only admin users can access this application.');
      }

      await _tokenStorage.saveSession(
        token: token,
        fullName: fullName.isEmpty ? userEmail : fullName,
        email: userEmail,
      );

      return AuthSession(
        accessToken: token,
        fullName: fullName.isEmpty ? userEmail : fullName,
        email: userEmail,
        roles: roles,
      );
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Login failed.');
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clear();
  }

  ApiException _mapDioError(DioException error, {required String fallback}) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      final title = data['title']?.toString();
      if (title != null && title.isNotEmpty) {
        return ApiException(title, statusCode: statusCode);
      }
    }

    if (statusCode == 401) {
      return ApiException('Invalid email or password.', statusCode: statusCode);
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        'Unable to reach the API. Check that SmartBooking is running.',
        statusCode: statusCode,
      );
    }

    return ApiException(fallback, statusCode: statusCode);
  }
}
