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

  /// Validates the stored session on app start:
  /// 1. the token must exist and must not be expired (exp claim check),
  /// 2. GET /api/auth/me must accept it - roles and names come from the
  ///    server, not from local assumptions.
  /// Falls back to token claims only when the API is unreachable (offline).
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

      // API unreachable: keep the session offline using validated token claims.
      final name = await _tokenStorage.readUserName();
      final email = await _tokenStorage.readUserEmail();
      final roles = JwtUtils.extractRoles(token);

      return AuthSession(
        accessToken: token,
        fullName: name ?? email ?? '',
        email: email ?? '',
        roles: roles.isEmpty ? const ['Customer'] : roles,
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

      return _parseAuthResponse(response.data, fallbackEmail: email.trim());
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Login failed.');
    }
  }

  Future<AuthSession> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    required String cityId,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/auth/register',
        data: {
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'email': email.trim(),
          'phoneNumber': phoneNumber.trim().isEmpty ? null : phoneNumber.trim(),
          'password': password,
          'confirmPassword': confirmPassword,
          'cityId': cityId,
        },
      );

      return _parseAuthResponse(response.data, fallbackEmail: email.trim());
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Registration failed.');
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clear();
  }

  Future<AuthSession> updateLocalProfileName(String fullName) async {
    await _tokenStorage.updateUserName(fullName);
    final session = await loadStoredSession();
    if (session == null) {
      throw ApiException('Session expired. Please sign in again.');
    }
    return session;
  }

  Future<AuthSession> _parseAuthResponse(
    Map<String, dynamic>? data, {
    required String fallbackEmail,
  }) async {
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
    final userEmail = user['email']?.toString() ?? fallbackEmail;
    final fullName = '$firstName $lastName'.trim();

    if (token.isEmpty) {
      throw ApiException('Authentication response did not include an access token.');
    }

    if (!roles.contains('Customer')) {
      throw ApiException('Only customer accounts can use the mobile app.');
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
