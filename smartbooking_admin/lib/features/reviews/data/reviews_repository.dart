import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/review_models.dart';

class ReviewsRepository {
  ReviewsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedReviews> getReviews(ReviewsQuery query) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/reviews',
        queryParameters: query.toQueryParameters(),
      );

      return PagedReviews.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to load reviews.');
    }
  }

  Future<AdminReviewItem> approveReview(String id) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>('/api/reviews/$id/approve');
      final data = response.data ?? {};
      return AdminReviewItem.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to approve review.');
    }
  }

  Future<void> rejectReview(String id, {String? reason}) async {
    try {
      await _apiClient.post<Map<String, dynamic>>(
        '/api/reviews/$id/reject',
        data: reason == null || reason.trim().isEmpty ? null : {'reason': reason.trim()},
      );
    } on DioException catch (error) {
      throw _mapDioError(error, fallback: 'Failed to reject review.');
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
