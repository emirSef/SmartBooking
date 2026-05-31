import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_config.dart';
import '../../../core/api/api_exception.dart';
import '../models/service_models.dart';

class ServicesRepository {
  ServicesRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ServiceItem>> getServices(ServicesQuery query) async {
    final queryParameters = query.toQueryParameters();

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/services',
        queryParameters: queryParameters,
      );

      _logServicesResponse(
        queryParameters: queryParameters,
        statusCode: response.statusCode,
        data: response.data,
      );

      final services = parseServiceItems(response.data);
      if (services.isEmpty && response.data != null) {
        debugPrint(
          '[ServicesAPI] Parsed 0 services from response shape: '
          '${describeResponseShape(response.data)}',
        );
      }

      return services;
    } on DioException catch (error) {
      _logServicesError(queryParameters: queryParameters, error: error);
      throw _mapDioError(error, fallback: 'Failed to load services.');
    } catch (error, stackTrace) {
      debugPrint('[ServicesAPI] Unexpected services error: $error');
      debugPrint('[ServicesAPI] $stackTrace');
      throw ApiException('Failed to load services.');
    }
  }

  Future<ServiceItem> getById(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/services/$id',
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Service not found.');
      }

      return ServiceItem.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load service details.');
    }
  }

  void _logServicesResponse({
    required Map<String, dynamic> queryParameters,
    required int? statusCode,
    required Map<String, dynamic>? data,
  }) {
    if (!kDebugMode) {
      return;
    }

    final uri = Uri.parse(ApiConfig.baseUrl).replace(
      path: '/api/services',
      queryParameters: queryParameters.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );

    debugPrint('[ServicesAPI] GET $uri');
    debugPrint('[ServicesAPI] status=$statusCode shape=${describeResponseShape(data)}');
    if (data != null) {
      final preview = data.length > 400 ? '${data.toString().substring(0, 400)}...' : data;
      debugPrint('[ServicesAPI] body=$preview');
    }
  }

  void _logServicesError({
    required Map<String, dynamic> queryParameters,
    required DioException error,
  }) {
    if (!kDebugMode) {
      return;
    }

    final uri = error.requestOptions.uri;
    debugPrint('[ServicesAPI] ERROR GET $uri');
    debugPrint('[ServicesAPI] status=${error.response?.statusCode} type=${error.type}');
    debugPrint(
      '[ServicesAPI] response shape=${describeResponseShape(error.response?.data)}',
    );
    debugPrint('[ServicesAPI] message=${error.message}');
    debugPrint('[ServicesAPI] parsed=${_mapDioError(error, fallback: 'Failed to load services.').message}');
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

    if (response?.statusCode == 404) {
      return ApiException('Service not found.', statusCode: 404);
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
