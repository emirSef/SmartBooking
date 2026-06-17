import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/search_history_repository.dart';
import '../data/services_repository.dart';
import '../models/service_models.dart';

final searchHistoryRepositoryProvider = Provider<SearchHistoryRepository>((ref) {
  return SearchHistoryRepository(ref.watch(apiClientProvider));
});

final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository(ref.watch(apiClientProvider));
});

class ServicesState {
  const ServicesState({
    this.allServices = const [],
    this.filteredServices = const [],
    this.categories = const [],
    this.query = const ServicesQuery(),
    this.initialCategoryName,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<ServiceItem> allServices;
  final List<ServiceItem> filteredServices;
  final List<ServiceCategoryOption> categories;
  final ServicesQuery query;
  final String? initialCategoryName;
  final bool isLoading;
  final String? errorMessage;

  ServicesState copyWith({
    List<ServiceItem>? allServices,
    List<ServiceItem>? filteredServices,
    List<ServiceCategoryOption>? categories,
    ServicesQuery? query,
    String? initialCategoryName,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ServicesState(
      allServices: allServices ?? this.allServices,
      filteredServices: filteredServices ?? this.filteredServices,
      categories: categories ?? this.categories,
      query: query ?? this.query,
      initialCategoryName: initialCategoryName ?? this.initialCategoryName,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ServicesNotifier extends StateNotifier<ServicesState> {
  ServicesNotifier(
    this._repository,
    this._searchHistoryRepository, {
    String? initialCategoryName,
  }) : super(ServicesState(initialCategoryName: initialCategoryName));

  final ServicesRepository _repository;
  final SearchHistoryRepository _searchHistoryRepository;
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> loadServices() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final services = await _repository.getServices(state.query);
      final categories = extractCategories(services);
      final query = _applyInitialCategory(categories);

      state = state.copyWith(
        allServices: services,
        categories: categories,
        query: query,
        isLoading: false,
      );
      _applyFilters();
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  ServicesQuery _applyInitialCategory(List<ServiceCategoryOption> categories) {
    final initialName = state.initialCategoryName?.trim();
    if (initialName == null || initialName.isEmpty) {
      return state.query;
    }

    for (final category in categories) {
      if (category.name.toLowerCase() == initialName.toLowerCase()) {
        return state.query.copyWith(categoryId: category.id);
      }
    }

    return state.query;
  }

  void updateSearch(String search) {
    state = state.copyWith(query: state.query.copyWith(search: search));
    _applyFilters();
    _scheduleSearchHistory(search);
  }

  void _scheduleSearchHistory(String search) {
    _searchDebounce?.cancel();

    final normalized = search.trim();
    if (normalized.length < 2) {
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 600), () {
      unawaited(_searchHistoryRepository.recordQuery(normalized));
    });
  }

  void selectCategory(String? categoryId) {
    state = state.copyWith(
      query: categoryId == null
          ? state.query.copyWith(clearCategory: true)
          : state.query.copyWith(categoryId: categoryId),
    );
    _applyFilters();
  }

  void _applyFilters() {
    final search = state.query.search.trim().toLowerCase();
    final categoryId = state.query.categoryId;

    final filtered = state.allServices.where((service) {
      if (!service.isActive) {
        return false;
      }

      if (categoryId != null && service.categoryId != categoryId) {
        return false;
      }

      if (search.isEmpty) {
        return true;
      }

      return service.name.toLowerCase().contains(search) ||
          service.description.toLowerCase().contains(search) ||
          service.categoryName.toLowerCase().contains(search);
    }).toList();

    state = state.copyWith(filteredServices: filtered);
  }
}

final servicesProvider =
    StateNotifierProvider.family<ServicesNotifier, ServicesState, String?>(
  (ref, initialCategoryName) {
    final notifier = ServicesNotifier(
      ref.watch(servicesRepositoryProvider),
      ref.watch(searchHistoryRepositoryProvider),
      initialCategoryName: initialCategoryName,
    );
    ref.onDispose(notifier.dispose);
    return notifier;
  },
);

class ServiceDetailsState {
  const ServiceDetailsState({
    this.service,
    this.isLoading = false,
    this.errorMessage,
  });

  final ServiceItem? service;
  final bool isLoading;
  final String? errorMessage;

  ServiceDetailsState copyWith({
    ServiceItem? service,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ServiceDetailsState(
      service: service ?? this.service,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ServiceDetailsNotifier extends StateNotifier<ServiceDetailsState> {
  ServiceDetailsNotifier(this._repository, this._serviceId)
      : super(const ServiceDetailsState());

  final ServicesRepository _repository;
  final String _serviceId;

  Future<void> loadService() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final service = await _repository.getById(_serviceId);
      state = state.copyWith(service: service, isLoading: false);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }
}

final serviceDetailsProvider =
    StateNotifierProvider.family<ServiceDetailsNotifier, ServiceDetailsState, String>(
  (ref, serviceId) {
    return ServiceDetailsNotifier(
      ref.watch(servicesRepositoryProvider),
      serviceId,
    );
  },
);
