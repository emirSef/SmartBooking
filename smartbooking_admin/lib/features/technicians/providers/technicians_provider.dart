import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/technicians_repository.dart';
import '../models/technician_models.dart';

final techniciansRepositoryProvider = Provider<TechniciansRepository>((ref) {
  return TechniciansRepository(ref.watch(apiClientProvider));
});

class TechniciansState {
  const TechniciansState({
    this.query = const TechniciansQuery(),
    this.page,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final TechniciansQuery query;
  final PagedTechnicians? page;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  TechniciansState copyWith({
    TechniciansQuery? query,
    PagedTechnicians? page,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return TechniciansState(
      query: query ?? this.query,
      page: page ?? this.page,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class TechniciansNotifier extends StateNotifier<TechniciansState> {
  TechniciansNotifier(this._repository) : super(const TechniciansState());

  final TechniciansRepository _repository;

  Future<void> load({bool resetPage = false}) async {
    final query = resetPage ? state.query.copyWith(page: 1) : state.query;

    state = state.copyWith(query: query, isLoading: true, clearError: true, clearSuccess: true);

    try {
      final page = await _repository.getTechnicians(query);
      state = state.copyWith(page: page, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> applyFilters(TechniciansQuery query) async {
    state = state.copyWith(query: query.copyWith(page: 1));
    await load();
  }

  Future<void> goToPage(int page) async {
    state = state.copyWith(query: state.query.copyWith(page: page));
    await load();
  }

  Future<void> create(CreateTechnicianFormData data) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.createTechnician(data);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Technician created successfully.',
      );
      await load(resetPage: true);
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final techniciansProvider = StateNotifierProvider<TechniciansNotifier, TechniciansState>((ref) {
  return TechniciansNotifier(ref.watch(techniciansRepositoryProvider));
});
