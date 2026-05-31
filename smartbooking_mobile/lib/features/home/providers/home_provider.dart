import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../services/models/service_models.dart';
import '../data/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.watch(apiClientProvider));
});

class HomeState {
  const HomeState({
    this.services = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<ServiceItem> services;
  final bool isLoading;
  final String? errorMessage;

  HomeState copyWith({
    List<ServiceItem>? services,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      services: services ?? this.services,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  HomeNotifier(this._repository) : super(const HomeState());

  final HomeRepository _repository;

  Future<void> loadRecommendations() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final services = await _repository.getRecommendedServices();
      state = state.copyWith(
        services: services,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(ref.watch(homeRepositoryProvider));
});
