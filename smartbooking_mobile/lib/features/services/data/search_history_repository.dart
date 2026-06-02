import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';

class SearchHistoryRepository {
  SearchHistoryRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<void> recordQuery(String query) async {
    final normalized = query.trim();
    if (normalized.length < 2) {
      return;
    }

    try {
      await _apiClient.post<void>(
        '/api/search-history',
        data: {'query': normalized},
      );
    } on DioException {
      // Search history supports recommendations; failures must not block search.
    }
  }
}
