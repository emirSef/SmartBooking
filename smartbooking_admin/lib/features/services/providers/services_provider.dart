import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/services_repository.dart';
import '../models/service_models.dart';

final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository(ref.watch(apiClientProvider));
});

class ServicesState {
  const ServicesState({
    this.query = const ServicesQuery(),
    this.page,
    this.categories = const [],
    this.selectedService,
    this.selectedId,
    this.isLoading = false,
    this.isLoadingDetails = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final ServicesQuery query;
  final PagedServices? page;
  final List<ServiceCategoryItem> categories;
  final ServiceItem? selectedService;
  final String? selectedId;
  final bool isLoading;
  final bool isLoadingDetails;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  ServicesState copyWith({
    ServicesQuery? query,
    PagedServices? page,
    List<ServiceCategoryItem>? categories,
    ServiceItem? selectedService,
    String? selectedId,
    bool? isLoading,
    bool? isLoadingDetails,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearSelection = false,
    bool clearDetails = false,
  }) {
    return ServicesState(
      query: query ?? this.query,
      page: page ?? this.page,
      categories: categories ?? this.categories,
      selectedService: clearDetails ? null : (selectedService ?? this.selectedService),
      selectedId: clearSelection ? null : (selectedId ?? this.selectedId),
      isLoading: isLoading ?? this.isLoading,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class ServicesNotifier extends StateNotifier<ServicesState> {
  ServicesNotifier(this._repository) : super(const ServicesState());

  final ServicesRepository _repository;

  Future<void> initialize() async {
    await loadCategories();
    await loadServices(resetPage: true);
  }

  Future<void> loadCategories() async {
    try {
      final categories = await _repository.getCategories();
      state = state.copyWith(categories: categories);
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  Future<void> loadServices({bool resetPage = false}) async {
    final query = resetPage ? state.query.copyWith(page: 1) : state.query;

    state = state.copyWith(
      query: query,
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );

    try {
      final page = await _repository.getServices(query);
      state = state.copyWith(page: page, query: query, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> applyFilters(ServicesQuery query) async {
    state = state.copyWith(query: query.copyWith(page: 1));
    await loadServices();
  }

  Future<void> goToPage(int page) async {
    state = state.copyWith(query: state.query.copyWith(page: page));
    await loadServices();
  }

  Future<void> viewDetails(String id) async {
    state = state.copyWith(
      selectedId: id,
      isLoadingDetails: true,
      clearError: true,
      clearDetails: true,
    );

    try {
      final service = await _repository.getById(id);
      state = state.copyWith(selectedService: service, isLoadingDetails: false);
    } catch (error) {
      state = state.copyWith(
        isLoadingDetails: false,
        errorMessage: error.toString(),
        clearSelection: true,
      );
    }
  }

  void closeDetails() {
    state = state.copyWith(clearSelection: true, clearDetails: true);
  }

  Future<ServiceItem?> createService(ServiceFormData data) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final service = await _repository.create(data);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Service created successfully.',
      );
      await loadServices();
      return service;
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<ServiceItem?> updateService(String id, ServiceFormData data) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final service = await _repository.update(id, data);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Service updated successfully.',
        selectedId: id,
        selectedService: service,
      );
      await loadServices();
      return service;
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> deleteService(String id) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final result = await _repository.delete(id);
      final message = result.deactivated
          ? (result.message ?? 'Service was deactivated because it has linked appointments.')
          : 'Service deleted successfully.';

      state = state.copyWith(
        isActionInProgress: false,
        successMessage: message,
        clearSelection: state.selectedId == id,
        clearDetails: state.selectedId == id,
      );
      await loadServices();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final servicesProvider = StateNotifierProvider<ServicesNotifier, ServicesState>((ref) {
  return ServicesNotifier(ref.watch(servicesRepositoryProvider));
});
