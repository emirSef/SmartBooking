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

    // 401: token expired/invalid. Clear the session and let the router send the
    // user back to login instead of leaving a fake "logged in" state.
    if (statusCode == 401) {
      await _tokenStorage.clear();
      _getOnUnauthorized()?.call();
    } else if (statusCode == 403 && !path.contains('/api/auth/')) {
      // 403: authenticated but not allowed. Keep the session, just tell the
      // user they lack permission (do not log them out).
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

  Future<Response<List<int>>> getBytes(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _dio.get<List<int>>(
      path,
      queryParameters: queryParameters,
      options: Options(responseType: ResponseType.bytes),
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
