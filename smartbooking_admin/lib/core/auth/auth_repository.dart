import 'package:dio/dio.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../storage/token_storage.dart';
import 'auth_session.dart';
import 'jwt_utils.dart';

class AuthRepository {
  AuthRepository(this._apiClient, this._tokenStorage);

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<AuthSession?> loadStoredSession() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    if (JwtUtils.isExpired(token)) {
      await _tokenStorage.clear();
      return null;
    }

    try {
      final response = await _apiClient.get<Map<String, dynamic>>('/api/auth/me');
      final data = response.data;
      if (data == null) {
        await _tokenStorage.clear();
        return null;
      }

      final roles = (data['roles'] as List<dynamic>? ?? [])
          .map((role) => role.toString())
          .toList();
      if (!_canAccessPortal(roles)) {
        await _tokenStorage.clear();
        return null;
      }

      final firstName = data['firstName']?.toString() ?? '';
      final lastName = data['lastName']?.toString() ?? '';
      final email = data['email']?.toString() ?? '';
      final fullName = '$firstName $lastName'.trim();

      await _tokenStorage.saveSession(
        token: token,
        fullName: fullName.isEmpty ? email : fullName,
        email: email,
      );

      return AuthSession(
        accessToken: token,
        fullName: fullName.isEmpty ? email : fullName,
        email: email,
        roles: roles,
      );
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      if (statusCode == 401 || statusCode == 403 || statusCode == 404) {
        await _tokenStorage.clear();
        return null;
      }

      final roles = JwtUtils.extractRoles(token);
      if (!_canAccessPortal(roles)) {
        await _tokenStorage.clear();
        return null;
      }

      final name = await _tokenStorage.readUserName();
      final email = await _tokenStorage.readUserEmail();

      return AuthSession(
        accessToken: token,
        fullName: name ?? email ?? '',
        email: email ?? '',
        roles: roles,
      );
    }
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

      if (!_canAccessPortal(roles)) {
        throw ApiException(
          'Only admin and technician users can access this application.',
        );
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

  bool _canAccessPortal(List<String> roles) {
    return roles.contains('Admin') || roles.contains('Technician');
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
