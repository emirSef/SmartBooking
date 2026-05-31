import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/service_models.dart';

class ServicesRepository {
  ServicesRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedServices> getServices(ServicesQuery query) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/services',
        queryParameters: query.toQueryParameters(),
      );

      return PagedServices.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load services.');
    }
  }

  Future<ServiceItem> getById(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/services/$id',
      );

      return ServiceItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load service details.');
    }
  }

  Future<List<ServiceCategoryItem>> getCategories() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/service-categories',
        queryParameters: const {
          'isActive': true,
          'page': 1,
          'pageSize': 100,
        },
      );

      final items = response.data?['items'] as List<dynamic>? ?? [];
      return items
          .map((item) => ServiceCategoryItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load service categories.');
    }
  }

  Future<ServiceItem> create(ServiceFormData data) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/services',
        data: data.toCreateJson(),
      );

      return ServiceItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to create service.');
    }
  }

  Future<ServiceItem> update(String id, ServiceFormData data) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/api/services/$id',
        data: data.toUpdateJson(),
      );

      return ServiceItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to update service.');
    }
  }

  Future<ServiceDeleteResult> delete(String id) async {
    try {
      final response = await _apiClient.delete<dynamic>('/api/services/$id');

      if (response.statusCode == 204) {
        return const ServiceDeleteResult(deactivated: false);
      }

      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final serviceJson = data['service'] as Map<String, dynamic>?;
        return ServiceDeleteResult(
          deactivated: true,
          message: data['message']?.toString(),
          service: serviceJson == null ? null : ServiceItem.fromJson(serviceJson),
        );
      }

      return const ServiceDeleteResult(deactivated: false);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to delete service.');
    }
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
