import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/appointments_repository.dart';
import '../models/appointment_models.dart';

final appointmentsRepositoryProvider = Provider<AppointmentsRepository>((ref) {
  return AppointmentsRepository(ref.watch(apiClientProvider));
});

class AppointmentsState {
  const AppointmentsState({
    this.query = const AppointmentsQuery(),
    this.page,
    this.selectedDetails,
    this.selectedId,
    this.isLoading = false,
    this.isLoadingDetails = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final AppointmentsQuery query;
  final PagedAppointments? page;
  final AppointmentDetails? selectedDetails;
  final String? selectedId;
  final bool isLoading;
  final bool isLoadingDetails;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  AppointmentsState copyWith({
    AppointmentsQuery? query,
    PagedAppointments? page,
    AppointmentDetails? selectedDetails,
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
    return AppointmentsState(
      query: query ?? this.query,
      page: page ?? this.page,
      selectedDetails: clearDetails ? null : (selectedDetails ?? this.selectedDetails),
      selectedId: clearSelection ? null : (selectedId ?? this.selectedId),
      isLoading: isLoading ?? this.isLoading,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class AppointmentsNotifier extends StateNotifier<AppointmentsState> {
  AppointmentsNotifier(this._repository) : super(const AppointmentsState());

  final AppointmentsRepository _repository;

  Future<void> loadAppointments({bool resetPage = false}) async {
    final query = resetPage ? state.query.copyWith(page: 1) : state.query;

    state = state.copyWith(
      query: query,
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );

    try {
      final page = await _repository.getAppointments(query);
      state = state.copyWith(
        page: page,
        query: query,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> applyFilters(AppointmentsQuery query) async {
    state = state.copyWith(query: query.copyWith(page: 1));
    await loadAppointments();
  }

  Future<void> goToPage(int page) async {
    state = state.copyWith(query: state.query.copyWith(page: page));
    await loadAppointments();
  }

  Future<void> viewDetails(String id) async {
    state = state.copyWith(
      selectedId: id,
      isLoadingDetails: true,
      clearError: true,
      clearDetails: true,
    );

    try {
      final details = await _repository.getById(id);
      state = state.copyWith(
        selectedDetails: details,
        isLoadingDetails: false,
      );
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

  Future<void> confirmAppointment(String id, {required String technicianId}) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final details = await _repository.confirm(id, technicianId: technicianId);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Appointment confirmed and technician assigned.',
        selectedId: id,
        selectedDetails: details,
      );
      await loadAppointments();
    } catch (error) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: error.toString(),
      );
      rethrow;
    }
  }

  Future<void> assignTechnician({
    required String appointmentId,
    required String technicianId,
  }) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final details = await _repository.assignTechnician(
        appointmentId: appointmentId,
        technicianId: technicianId,
      );
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Technician assigned successfully.',
        selectedId: appointmentId,
        selectedDetails: details,
      );
      await loadAppointments();
    } catch (error) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: error.toString(),
      );
      rethrow;
    }
  }

  Future<void> cancelAppointment(String id, String reason) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final details = await _repository.cancel(id, reason);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Appointment cancelled successfully.',
        selectedId: id,
        selectedDetails: details,
      );
      await loadAppointments();
    } catch (error) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> createAppointment(CreateAppointmentFormData data) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final details = await _repository.createAppointment(data);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Appointment created successfully.',
        selectedId: details.id,
        selectedDetails: details,
      );
      await loadAppointments(resetPage: true);
    } catch (error) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: error.toString(),
      );
      rethrow;
    }
  }

  Future<void> refundPayment({
    required String paymentId,
    required bool useStripe,
    String? reason,
  }) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final details = await _repository.refundPayment(
        paymentId: paymentId,
        useStripe: useStripe,
        reason: reason,
      );
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Payment refunded successfully.',
        selectedId: details.id,
        selectedDetails: details,
      );
      await loadAppointments();
    } catch (error) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: error.toString(),
      );
      rethrow;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final appointmentsProvider =
    StateNotifierProvider<AppointmentsNotifier, AppointmentsState>((ref) {
  return AppointmentsNotifier(ref.watch(appointmentsRepositoryProvider));
});
