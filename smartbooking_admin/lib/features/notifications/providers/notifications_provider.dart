import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/notifications_repository.dart';
import '../models/notification_models.dart';

/// How often the notifications list auto-refreshes while the screen is open.
const _notificationsPollInterval = Duration(seconds: 45);

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return NotificationsRepository(ref.watch(apiClientProvider));
});

class NotificationsState {
  const NotificationsState({
    this.query = const NotificationsQuery(),
    this.page,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final NotificationsQuery query;
  final PagedNotifications? page;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  int get unreadCount =>
      page?.items.where((notification) => !notification.isRead).length ?? 0;

  NotificationsState copyWith({
    NotificationsQuery? query,
    PagedNotifications? page,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return NotificationsState(
      query: query ?? this.query,
      page: page ?? this.page,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  NotificationsNotifier(this._repository) : super(const NotificationsState());

  final NotificationsRepository _repository;
  Timer? _pollTimer;

  /// Starts periodic silent refreshes so the list stays current while the
  /// user has the notifications screen open.
  void startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      _notificationsPollInterval,
      (_) => load(silent: true),
    );
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> load({bool resetPage = false, bool silent = false}) async {
    final query = resetPage ? state.query.copyWith(page: 1) : state.query;

    if (!silent) {
      state = state.copyWith(
        query: query,
        isLoading: true,
        clearError: true,
        clearSuccess: true,
      );
    } else {
      state = state.copyWith(query: query);
    }

    try {
      final page = await _repository.getNotifications(query);
      state = state.copyWith(page: page, isLoading: false);
    } catch (error) {
      if (silent) {
        state = state.copyWith(isLoading: false);
      } else {
        state = state.copyWith(isLoading: false, errorMessage: error.toString());
      }
    }
  }

  Future<void> refresh({bool silent = false}) => load(silent: silent);

  Future<void> applyFilters(NotificationsQuery query) async {
    state = state.copyWith(query: query.copyWith(page: 1));
    await load();
  }

  Future<void> goToPage(int page) async {
    state = state.copyWith(query: state.query.copyWith(page: page));
    await load();
  }

  Future<void> markAsRead(String notificationId) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.markAsRead(notificationId);
      final currentPage = state.page;
      if (currentPage != null) {
        state = state.copyWith(
          isActionInProgress: false,
          page: PagedNotifications(
            items: [
              for (final notification in currentPage.items)
                if (notification.id == notificationId)
                  notification.copyWith(isRead: true, readAt: DateTime.now())
                else
                  notification,
            ],
            page: currentPage.page,
            pageSize: currentPage.pageSize,
            totalCount: currentPage.totalCount,
            totalPages: currentPage.totalPages,
          ),
        );
      }
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
    }
  }

  Future<void> markAllAsRead() async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      await _repository.markAllAsRead();
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'All notifications marked as read.',
      );
      await load();
    } catch (error) {
      state = state.copyWith(isActionInProgress: false, errorMessage: error.toString());
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  return NotificationsNotifier(ref.watch(notificationsRepositoryProvider));
});
