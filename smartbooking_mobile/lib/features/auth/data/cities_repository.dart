import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../models/city_option.dart';

/// Loads active cities from the backend lookup endpoint
/// (anonymous, so it also works on the registration screen).
final citiesProvider = FutureProvider<List<CityOption>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);

  try {
    final response = await apiClient.get<List<dynamic>>('/api/lookups/cities');
    final data = response.data ?? const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(CityOption.fromJson)
        .toList();
  } on DioException {
    throw ApiException('Failed to load cities. Check that the API is running.');
  }
});
