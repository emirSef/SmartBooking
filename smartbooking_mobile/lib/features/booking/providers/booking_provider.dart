import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/booking_repository.dart';
import '../models/booking_models.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(apiClientProvider));
});

class BookingSubmitState {
  const BookingSubmitState({
    this.isSubmitting = false,
    this.errorMessage,
    this.createdAppointment,
  });

  final bool isSubmitting;
  final String? errorMessage;
  final CreatedAppointment? createdAppointment;

  BookingSubmitState copyWith({
    bool? isSubmitting,
    String? errorMessage,
    CreatedAppointment? createdAppointment,
    bool clearError = false,
    bool clearCreated = false,
  }) {
    return BookingSubmitState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      createdAppointment: clearCreated ? null : (createdAppointment ?? this.createdAppointment),
    );
  }
}

class BookingSubmitNotifier extends StateNotifier<BookingSubmitState> {
  BookingSubmitNotifier(this._repository) : super(const BookingSubmitState());

  final BookingRepository _repository;

  Future<CreatedAppointment?> submit(CreateAppointmentRequest request) async {
    if (state.isSubmitting) {
      return null;
    }

    state = state.copyWith(isSubmitting: true, clearError: true, clearCreated: true);

    try {
      final created = await _repository.createAppointment(request);
      state = state.copyWith(isSubmitting: false, createdAppointment: created);
      return created;
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      );
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final bookingSubmitProvider =
    StateNotifierProvider<BookingSubmitNotifier, BookingSubmitState>((ref) {
  return BookingSubmitNotifier(ref.watch(bookingRepositoryProvider));
});

class AvailabilityState {
  const AvailabilityState({
    this.isLoading = false,
    this.slots = const [],
    this.errorMessage,
  });

  final bool isLoading;
  final List<AvailableSlot> slots;
  final String? errorMessage;

  AvailabilityState copyWith({
    bool? isLoading,
    List<AvailableSlot>? slots,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AvailabilityState(
      isLoading: isLoading ?? this.isLoading,
      slots: slots ?? this.slots,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Loads REAL free slots from the backend for a service + date.
class AvailabilityNotifier extends StateNotifier<AvailabilityState> {
  AvailabilityNotifier(this._repository) : super(const AvailabilityState());

  final BookingRepository _repository;

  Future<void> load({required String serviceId, required DateTime date}) async {
    state = state.copyWith(isLoading: true, clearError: true, slots: const []);

    try {
      final slots = await _repository.getAvailability(serviceId: serviceId, date: date);
      if (!mounted) return;
      state = state.copyWith(isLoading: false, slots: slots);
    } catch (error) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }
}

final availabilityProvider =
    StateNotifierProvider.autoDispose<AvailabilityNotifier, AvailabilityState>((ref) {
  return AvailabilityNotifier(ref.watch(bookingRepositoryProvider));
});
