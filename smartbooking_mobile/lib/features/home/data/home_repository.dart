import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../services/models/service_models.dart';

class HomeRepository {
  HomeRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ServiceItem>> getRecommendedServices() async {
    try {
      final recommendations = await _fetchRecommendations();
      if (recommendations.isNotEmpty) {
        return recommendations;
      }
    } catch (_) {
      // Fall through to services catalog.
    }

    return _fetchActiveServices();
  }

  Future<List<ServiceItem>> _fetchRecommendations() async {
    try {
      final response = await _apiClient.get<List<dynamic>>(
        '/api/recommendations/services',
      );

      final items = response.data ?? [];
      return items
          .map(
            (item) => ServiceItem.fromRecommendationJson(
              item as Map<String, dynamic>,
            ),
          )
          .where((service) => service.id.isNotEmpty)
          .toList();
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load recommendations.');
    }
  }

  Future<List<ServiceItem>> _fetchActiveServices() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/services',
        queryParameters: const {
          'page': 1,
          'pageSize': 6,
        },
      );

      return parseServiceItems(response.data);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load services.');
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
