import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/reference_data_models.dart';

class ReferenceDataRepository {
  ReferenceDataRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedReferenceItems<ServiceCategoryItem>> getCategories(ReferenceQuery query) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/service-categories',
        queryParameters: query.toQueryParameters(),
      );

      return PagedReferenceItems.fromJson(
        response.data ?? {},
        ServiceCategoryItem.fromJson,
      );
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load categories.');
    }
  }

  Future<ServiceCategoryItem> createCategory(CategoryFormData data) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/service-categories',
        data: data.toCreateJson(),
      );

      return ServiceCategoryItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to create category.');
    }
  }

  Future<ServiceCategoryItem> updateCategory(String id, CategoryFormData data) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/api/service-categories/$id',
        data: data.toUpdateJson(),
      );

      return ServiceCategoryItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to update category.');
    }
  }

  Future<ReferenceDeleteResult<ServiceCategoryItem>> deleteCategory(String id) async {
    try {
      final response = await _apiClient.delete<dynamic>('/api/service-categories/$id');

      if (response.statusCode == 204) {
        return const ReferenceDeleteResult(deactivated: false);
      }

      if (response.data is Map<String, dynamic>) {
        final payload = response.data as Map<String, dynamic>;
        final itemJson = payload['category'] as Map<String, dynamic>?;
        return ReferenceDeleteResult(
          deactivated: true,
          message: payload['message']?.toString(),
          item: itemJson == null ? null : ServiceCategoryItem.fromJson(itemJson),
        );
      }

      return const ReferenceDeleteResult(deactivated: false);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to delete category.');
    }
  }

  Future<SystemLookupsData> getSystemLookups() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>('/api/lookups/system');
      return SystemLookupsData.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load system lookups.');
    }
  }

  Future<List<CountryItem>> getCountries() async {
    try {
      final response = await _apiClient.get<List<dynamic>>('/api/cities/countries');
      return (response.data ?? [])
          .map((item) => CountryItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load countries.');
    }
  }

  Future<PagedReferenceItems<CityItem>> getCities(ReferenceQuery query) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/cities',
        queryParameters: query.toQueryParameters(),
      );

      return PagedReferenceItems.fromJson(
        response.data ?? {},
        CityItem.fromJson,
      );
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load cities.');
    }
  }

  Future<CityItem> createCity(CityFormData data) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/cities',
        data: data.toCreateJson(),
      );

      return CityItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to create city.');
    }
  }

  Future<CityItem> updateCity(String id, CityFormData data) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/api/cities/$id',
        data: data.toUpdateJson(),
      );

      return CityItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to update city.');
    }
  }

  Future<ReferenceDeleteResult<CityItem>> deleteCity(String id) async {
    try {
      final response = await _apiClient.delete<dynamic>('/api/cities/$id');

      if (response.statusCode == 204) {
        return const ReferenceDeleteResult(deactivated: false);
      }

      if (response.data is Map<String, dynamic>) {
        final payload = response.data as Map<String, dynamic>;
        final itemJson = payload['city'] as Map<String, dynamic>?;
        return ReferenceDeleteResult(
          deactivated: true,
          message: payload['message']?.toString(),
          item: itemJson == null ? null : CityItem.fromJson(itemJson),
        );
      }

      return const ReferenceDeleteResult(deactivated: false);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to delete city.');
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
