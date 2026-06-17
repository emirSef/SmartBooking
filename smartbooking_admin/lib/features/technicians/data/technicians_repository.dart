import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/technician_models.dart';

class TechniciansRepository {
  TechniciansRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedTechnicians> getTechnicians(TechniciansQuery query) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/technicians',
        queryParameters: query.toQueryParameters(),
      );

      return PagedTechnicians.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load technicians.');
    }
  }

  Future<TechnicianListItem> createTechnician(CreateTechnicianFormData data) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/technicians',
        data: data.toJson(),
      );

      return TechnicianListItem.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to create technician.');
    }
  }

  Future<List<CityLookupOption>> getCities() async {
    try {
      final response = await _apiClient.get<List<dynamic>>('/api/lookups/cities');
      return (response.data ?? [])
          .map((item) => CityLookupOption.fromJson(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load cities.');
    }
  }

  Future<List<ServiceLookupOption>> getServices() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/services',
        queryParameters: const {
          'page': 1,
          'pageSize': 100,
          'isActive': true,
        },
      );

      final items = response.data?['items'] as List<dynamic>? ?? [];
      return items
          .map(
            (item) => ServiceLookupOption(
              id: item['id']?.toString() ?? '',
              name: item['name']?.toString() ?? '',
            ),
          )
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load services.');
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
      final message = map['message']?.toString();
      if (message != null && message.isNotEmpty) {
        return ApiException(message, statusCode: response?.statusCode);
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
