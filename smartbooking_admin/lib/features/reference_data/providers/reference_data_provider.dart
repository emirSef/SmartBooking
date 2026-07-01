import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/reference_data_repository.dart';
import '../models/reference_data_models.dart';

final referenceDataRepositoryProvider = Provider<ReferenceDataRepository>((ref) {
  return ReferenceDataRepository(ref.watch(apiClientProvider));
});

/// Read-only reference data (countries + system lookups) shown on the
/// "System Lookups" tab. Values are managed by the backend, so this is a
/// simple fetch with no mutations.
final systemLookupsProvider = FutureProvider.autoDispose<ReferenceLookups>((ref) async {
  final repository = ref.watch(referenceDataRepositoryProvider);
  final results = await Future.wait([
    repository.getCountries(),
    repository.getSystemLookups(),
  ]);

  return ReferenceLookups(
    countries: results[0] as List<CountryItem>,
    system: results[1] as SystemLookupsData,
  );
});

class CategoriesState {
  const CategoriesState({
    this.query = const ReferenceQuery(),
    this.page,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final ReferenceQuery query;
  final PagedReferenceItems<ServiceCategoryItem>? page;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  CategoriesState copyWith({
    ReferenceQuery? query,
    PagedReferenceItems<ServiceCategoryItem>? page,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return CategoriesState(
      query: query ?? this.query,
      page: page ?? this.page,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class CategoriesNotifier extends StateNotifier<CategoriesState> {
  CategoriesNotifier(this._repository) : super(const CategoriesState());

  final ReferenceDataRepository _repository;

  Future<void> load({bool resetPage = false}) async {
    final query = resetPage ? state.query.copyWith(page: 1) : state.query;

    state = state.copyWith(query: query, isLoading: true, clearError: true, clearSuccess: true);

    try {
      final page = await _repository.getCategories(query);
      state = state.copyWith(page: page, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> applyFilters(ReferenceQuery query) async {
    state = state.copyWith(query: query.copyWith(page: 1));
    await load();
  }

  Future<void> goToPage(int page) async {
    state = state.copyWith(query: state.query.copyWith(page: page));
    await load();
  }

  Future<void> create(CategoryFormData data) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.createCategory(data);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Category created successfully.',
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> update(String id, CategoryFormData data) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.updateCategory(id, data);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Category updated successfully.',
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final result = await _repository.deleteCategory(id);
      final message = result.deactivated
          ? (result.message ?? 'Category was deactivated because it has linked services.')
          : 'Category deleted successfully.';

      state = state.copyWith(
        isActionInProgress: false,
        successMessage: message,
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final categoriesProvider = StateNotifierProvider<CategoriesNotifier, CategoriesState>((ref) {
  return CategoriesNotifier(ref.watch(referenceDataRepositoryProvider));
});

class CitiesState {
  const CitiesState({
    this.query = const ReferenceQuery(),
    this.page,
    this.countries = const [],
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final ReferenceQuery query;
  final PagedReferenceItems<CityItem>? page;
  final List<CountryItem> countries;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  CitiesState copyWith({
    ReferenceQuery? query,
    PagedReferenceItems<CityItem>? page,
    List<CountryItem>? countries,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return CitiesState(
      query: query ?? this.query,
      page: page ?? this.page,
      countries: countries ?? this.countries,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class CitiesNotifier extends StateNotifier<CitiesState> {
  CitiesNotifier(this._repository) : super(const CitiesState());

  final ReferenceDataRepository _repository;

  Future<void> initialize() async {
    await loadCountries();
    await load(resetPage: true);
  }

  Future<void> loadCountries() async {
    try {
      final countries = await _repository.getCountries();
      state = state.copyWith(countries: countries);
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  Future<void> load({bool resetPage = false}) async {
    final query = resetPage ? state.query.copyWith(page: 1) : state.query;

    state = state.copyWith(query: query, isLoading: true, clearError: true, clearSuccess: true);

    try {
      final page = await _repository.getCities(query);
      state = state.copyWith(page: page, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> applyFilters(ReferenceQuery query) async {
    state = state.copyWith(query: query.copyWith(page: 1));
    await load();
  }

  Future<void> goToPage(int page) async {
    state = state.copyWith(query: state.query.copyWith(page: page));
    await load();
  }

  Future<void> create(CityFormData data) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.createCity(data);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'City created successfully.',
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> update(String id, CityFormData data) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.updateCity(id, data);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'City updated successfully.',
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final result = await _repository.deleteCity(id);
      final message = result.deactivated
          ? (result.message ?? 'City was deactivated because it has linked users.')
          : 'City deleted successfully.';

      state = state.copyWith(
        isActionInProgress: false,
        successMessage: message,
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final citiesProvider = StateNotifierProvider<CitiesNotifier, CitiesState>((ref) {
  return CitiesNotifier(ref.watch(referenceDataRepositoryProvider));
});
