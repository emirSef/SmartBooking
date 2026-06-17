import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../appointments/data/appointments_repository.dart';
import '../../appointments/models/appointment_models.dart';
import '../../appointments/providers/appointments_provider.dart';

enum TechnicianAppointmentFilter {
  today,
  upcoming,
  inProgress,
  completed,
  all,
}

extension TechnicianAppointmentFilterX on TechnicianAppointmentFilter {
  String get label {
    switch (this) {
      case TechnicianAppointmentFilter.today:
        return 'Today';
      case TechnicianAppointmentFilter.upcoming:
        return 'Upcoming';
      case TechnicianAppointmentFilter.inProgress:
        return 'In Progress';
      case TechnicianAppointmentFilter.completed:
        return 'Completed';
      case TechnicianAppointmentFilter.all:
        return 'All';
    }
  }

  AppointmentsQuery toQuery() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final tomorrowStart = todayStart.add(const Duration(days: 1));

    switch (this) {
      case TechnicianAppointmentFilter.today:
        return AppointmentsQuery(
          dateFrom: todayStart,
          dateTo: todayEnd,
          pageSize: 50,
        );
      case TechnicianAppointmentFilter.upcoming:
        return AppointmentsQuery(
          dateFrom: tomorrowStart,
          pageSize: 50,
        );
      case TechnicianAppointmentFilter.inProgress:
        return AppointmentsQuery(
          statusId: AppointmentStatuses.inProgress,
          pageSize: 50,
        );
      case TechnicianAppointmentFilter.completed:
        return AppointmentsQuery(
          statusId: AppointmentStatuses.completed,
          pageSize: 50,
        );
      case TechnicianAppointmentFilter.all:
        return const AppointmentsQuery(pageSize: 50);
    }
  }
}

class TechnicianAppointmentsState {
  const TechnicianAppointmentsState({
    this.filter = TechnicianAppointmentFilter.all,
    this.page,
    this.actionAppointmentId,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final TechnicianAppointmentFilter filter;
  final PagedAppointments? page;
  final String? actionAppointmentId;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  List<AppointmentListItem> get items => page?.items ?? [];

  TechnicianAppointmentsState copyWith({
    TechnicianAppointmentFilter? filter,
    PagedAppointments? page,
    String? actionAppointmentId,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearActionId = false,
  }) {
    return TechnicianAppointmentsState(
      filter: filter ?? this.filter,
      page: page ?? this.page,
      actionAppointmentId:
          clearActionId ? null : (actionAppointmentId ?? this.actionAppointmentId),
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class TechnicianAppointmentsNotifier extends StateNotifier<TechnicianAppointmentsState> {
  TechnicianAppointmentsNotifier(this._repository)
      : super(const TechnicianAppointmentsState());

  final AppointmentsRepository _repository;

  Future<void> loadAppointments({TechnicianAppointmentFilter? filter}) async {
    final activeFilter = filter ?? state.filter;
    final query = activeFilter.toQuery();

    state = state.copyWith(
      filter: activeFilter,
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );

    try {
      final page = await _repository.getAppointments(query);
      state = state.copyWith(
        page: page,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> startAppointment(String id) async {
    await _runAction(
      id: id,
      action: () => _repository.start(id),
      successMessage: 'Appointment started.',
    );
  }

  Future<void> completeAppointment(String id) async {
    await _runAction(
      id: id,
      action: () => _repository.complete(id),
      successMessage: 'Appointment completed.',
    );
  }

  Future<void> _runAction({
    required String id,
    required Future<AppointmentDetails> Function() action,
    required String successMessage,
  }) async {
    state = state.copyWith(
      actionAppointmentId: id,
      isActionInProgress: true,
      clearError: true,
      clearSuccess: true,
    );

    try {
      await action();
      final page = await _repository.getAppointments(state.filter.toQuery());
      state = state.copyWith(
        page: page,
        isActionInProgress: false,
        clearActionId: true,
        successMessage: successMessage,
      );
    } catch (error) {
      state = state.copyWith(
        isActionInProgress: false,
        clearActionId: true,
        errorMessage: error.toString(),
      );
    }
  }
}

final technicianAppointmentsProvider =
    StateNotifierProvider<TechnicianAppointmentsNotifier, TechnicianAppointmentsState>(
  (ref) => TechnicianAppointmentsNotifier(ref.watch(appointmentsRepositoryProvider)),
);
