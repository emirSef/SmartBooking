import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/users_repository.dart';
import '../models/user_models.dart';

final usersRepositoryProvider = Provider<UsersRepository>((ref) {
  return UsersRepository(ref.watch(apiClientProvider));
});

class UsersState {
  const UsersState({
    this.query = const UsersQuery(),
    this.page,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final UsersQuery query;
  final PagedUsers? page;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  UsersState copyWith({
    UsersQuery? query,
    PagedUsers? page,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return UsersState(
      query: query ?? this.query,
      page: page ?? this.page,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class UsersNotifier extends StateNotifier<UsersState> {
  UsersNotifier(this._repository) : super(const UsersState());

  final UsersRepository _repository;

  Future<void> load({bool resetPage = false}) async {
    final query = resetPage ? state.query.copyWith(page: 1) : state.query;

    state = state.copyWith(query: query, isLoading: true, clearError: true, clearSuccess: true);

    try {
      final page = await _repository.getUsers(query);
      state = state.copyWith(page: page, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> applyFilters(UsersQuery query) async {
    if (kDebugMode) {
      debugPrint(
        '[UsersFilter] search="${query.search}" role=${query.role} status=${query.isActive}',
      );
    }
    state = state.copyWith(query: query.copyWith(page: 1));
    await load();
  }

  Future<void> goToPage(int page) async {
    state = state.copyWith(query: state.query.copyWith(page: page));
    await load();
  }

  Future<void> updateUser(String id, UserFormData data) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.updateUser(id, data);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'User updated successfully.',
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> setActive(String id, {required bool active}) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      if (active) {
        await _repository.activateUser(id);
      } else {
        await _repository.deactivateUser(id);
      }
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: active ? 'User activated.' : 'User deactivated.',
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

final usersProvider = StateNotifierProvider<UsersNotifier, UsersState>((ref) {
  return UsersNotifier(ref.watch(usersRepositoryProvider));
});
