import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../data/bookings_repository.dart';
import '../models/booking_models.dart';

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository(ref.watch(apiClientProvider));
});

class BookingsState {
  const BookingsState({
    this.appointments = const [],
    this.filter = BookingsFilter.upcoming,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
  });

  final List<BookingAppointment> appointments;
  final BookingsFilter filter;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;

  List<BookingAppointment> get filteredAppointments {
    final filtered = appointments.where((item) => item.matchesFilter(filter)).toList();

    filtered.sort((a, b) {
      if (filter == BookingsFilter.upcoming) {
        return a.startAt.compareTo(b.startAt);
      }
      return b.startAt.compareTo(a.startAt);
    });

    return filtered;
  }

  BookingsState copyWith({
    List<BookingAppointment>? appointments,
    BookingsFilter? filter,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return BookingsState(
      appointments: appointments ?? this.appointments,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class BookingsNotifier extends StateNotifier<BookingsState> {
  BookingsNotifier(this._repository) : super(const BookingsState());

  final BookingsRepository _repository;

  Future<void> loadBookings() async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);

    try {
      final appointments = await _repository.getMyAppointments();
      state = state.copyWith(
        appointments: appointments,
        isLoading: false,
      );
    } on ApiException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.message,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  void setFilter(BookingsFilter filter) {
    state = state.copyWith(filter: filter, clearError: true);
  }

  Future<void> cancelAppointment(String id) async {
    state = state.copyWith(isActionInProgress: true, clearError: true, clearSuccess: true);

    try {
      await _repository.cancelAppointment(id);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Appointment cancelled successfully.',
      );
      await loadBookings();
    } on ApiException catch (error) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: error.message,
      );
    } catch (error) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: error.toString(),
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final bookingsProvider = StateNotifierProvider<BookingsNotifier, BookingsState>((ref) {
  return BookingsNotifier(ref.watch(bookingsRepositoryProvider));
});
