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
    this.notifications = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<AppNotification> notifications;
  final bool isLoading;
  final String? errorMessage;

  int get unreadCount =>
      notifications.where((notification) => !notification.isRead).length;

  NotificationsState copyWith({
    List<AppNotification>? notifications,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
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
      (_) => refresh(silent: true),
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

  Future<void> refresh({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(isLoading: true, clearError: true);
    }

    try {
      final result = await _repository.getNotifications();
      state = state.copyWith(
        notifications: result.items,
        isLoading: false,
        clearError: true,
      );
    } catch (error) {
      if (silent) {
        state = state.copyWith(isLoading: false);
      } else {
        state = state.copyWith(isLoading: false, errorMessage: error.toString());
      }
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _repository.markAsRead(notificationId);
      state = state.copyWith(
        notifications: [
          for (final notification in state.notifications)
            if (notification.id == notificationId)
              notification.copyWith(isRead: true, readAt: DateTime.now())
            else
              notification,
        ],
      );
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();
      state = state.copyWith(
        notifications: [
          for (final notification in state.notifications)
            notification.isRead
                ? notification
                : notification.copyWith(isRead: true, readAt: DateTime.now()),
        ],
      );
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  return NotificationsNotifier(ref.watch(notificationsRepositoryProvider));
});
