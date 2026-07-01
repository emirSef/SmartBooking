import 'package:dio/dio.dart';

import '../app_globals.dart';
import '../storage/token_storage.dart';
import 'api_config.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage, this._getOnUnauthorized);

  final TokenStorage _tokenStorage;
  final void Function()? Function() _getOnUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    // Expired or invalid token: clear the session and send the user to login
    // instead of leaving the UI in a fake "logged in" state.
    if (statusCode == 401) {
      await _tokenStorage.clear();
      _getOnUnauthorized()?.call();
    } else if (statusCode == 403 && !path.contains('/api/auth/')) {
      // Authenticated but not allowed: keep the session, just inform the user.
      showGlobalMessage(
        'You do not have permission to perform this action.',
        isError: true,
      );
    }
    handler.next(err);
  }
}

class ApiClient {
  ApiClient(this._tokenStorage)
      : _dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.add(AuthInterceptor(_tokenStorage, () => onUnauthorized));
  }

  final TokenStorage _tokenStorage;
  final Dio _dio;

  /// Invoked after a 401 response clears the stored session, so the auth
  /// state can transition to unauthenticated and the router can show login.
  void Function()? onUnauthorized;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) {
    return _dio.post<T>(path, data: data, queryParameters: queryParameters);
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) {
    return _dio.put<T>(path, data: data, queryParameters: queryParameters);
  }

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) {
    return _dio.delete<T>(path, data: data, queryParameters: queryParameters);
  }
}
