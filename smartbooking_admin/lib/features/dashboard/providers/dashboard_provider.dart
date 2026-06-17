import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/dashboard_repository.dart';
import '../models/dashboard_models.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(apiClientProvider));
});

class DashboardState {
  const DashboardState({
    this.data,
    this.isLoading = false,
    this.errorMessage,
  });

  final DashboardData? data;
  final bool isLoading;
  final String? errorMessage;

  DashboardState copyWith({
    DashboardData? data,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearData = false,
  }) {
    return DashboardState(
      data: clearData ? null : (data ?? this.data),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier(this._repository) : super(const DashboardState());

  final DashboardRepository _repository;

  Future<void> load({Map<String, dynamic>? queryParameters}) async {
    state = state.copyWith(isLoading: true, clearError: true, clearData: true);

    try {
      final data = await _repository.loadDashboard(queryParameters: queryParameters);
      state = DashboardState(data: data);
    } catch (error) {
      state = DashboardState(
        errorMessage: error.toString(),
      );
    }
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier(ref.watch(dashboardRepositoryProvider));
});
