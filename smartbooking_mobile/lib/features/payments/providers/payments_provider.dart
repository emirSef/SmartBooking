import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../bookings/data/bookings_repository.dart';
import '../../bookings/providers/bookings_provider.dart';
import '../data/payments_repository.dart';
import '../models/payment_models.dart';

final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) {
  return PaymentsRepository(ref.watch(apiClientProvider));
});

class PaymentsState {
  const PaymentsState({
    this.payments = const [],
    this.filter = PaymentsFilter.all,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
    this.demoNoticeMessage,
  });

  final List<PaymentItem> payments;
  final PaymentsFilter filter;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;
  final String? demoNoticeMessage;

  List<PaymentItem> get filteredPayments {
    final filtered = payments.where((item) => item.matchesFilter(filter)).toList();
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  PaymentsState copyWith({
    List<PaymentItem>? payments,
    PaymentsFilter? filter,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    String? demoNoticeMessage,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearDemoNotice = false,
  }) {
    return PaymentsState(
      payments: payments ?? this.payments,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
      demoNoticeMessage:
          clearDemoNotice ? null : (demoNoticeMessage ?? this.demoNoticeMessage),
    );
  }
}

class PaymentsNotifier extends StateNotifier<PaymentsState> {
  PaymentsNotifier(this._repository, this._bookingsRepository) : super(const PaymentsState());

  final PaymentsRepository _repository;
  final BookingsRepository _bookingsRepository;

  Future<void> loadPayments() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
      clearDemoNotice: true,
    );

    try {
      final payments = await _repository.getPayments();
      final appointments = await _bookingsRepository.getMyAppointments();
      final appointmentMap = {for (final item in appointments) item.id: item};

      final enriched = payments
          .map((payment) {
            final appointment = appointmentMap[payment.appointmentId];
            if (appointment == null) {
              return payment;
            }

            return payment.copyWithAppointment(
              appointmentStartAt: appointment.startAt,
              appointmentEndAt: appointment.endAt,
            );
          })
          .toList();

      state = state.copyWith(
        payments: enriched,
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

  void setFilter(PaymentsFilter filter) {
    state = state.copyWith(filter: filter, clearError: true);
  }

  Future<void> payNow(PaymentItem payment) async {
    state = state.copyWith(
      isActionInProgress: true,
      clearError: true,
      clearSuccess: true,
      clearDemoNotice: true,
    );

    try {
      await _repository.createStripePaymentIntent(payment.appointmentId);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Stripe payment intent created successfully.',
      );
    } catch (error) {
      await _handlePayActionFailure(error);
    }
  }

  Future<void> payForAppointment({
    required String appointmentId,
    required bool createPaymentFirst,
  }) async {
    state = state.copyWith(
      isActionInProgress: true,
      clearError: true,
      clearSuccess: true,
      clearDemoNotice: true,
    );

    var paymentCreated = false;

    try {
      if (createPaymentFirst) {
        try {
          await _repository.createPayment(appointmentId);
          paymentCreated = true;
        } on ApiException catch (error) {
          final message = error.message.toLowerCase();
          if (!message.contains('already exists')) {
            rethrow;
          }
        }
      }

      await _repository.createStripePaymentIntent(appointmentId);
      state = state.copyWith(
        isActionInProgress: false,
        successMessage: 'Stripe payment intent created successfully.',
      );
      await loadPayments();
    } catch (error) {
      await _handlePayActionFailure(error, refreshPayments: paymentCreated);
    }
  }

  Future<void> _handlePayActionFailure(
    Object error, {
    bool refreshPayments = false,
  }) async {
    final message = error is ApiException ? error.message : error.toString();

    if (PaymentDemoMessages.isStripeNotConfiguredError(message)) {
      if (refreshPayments) {
        await loadPayments();
      }

      state = state.copyWith(
        isActionInProgress: false,
        demoNoticeMessage: PaymentDemoMessages.stripeNotConfigured,
      );
      return;
    }

    state = state.copyWith(
      isActionInProgress: false,
      errorMessage: message,
    );
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true, clearDemoNotice: true);
  }
}

final paymentsProvider = StateNotifierProvider<PaymentsNotifier, PaymentsState>((ref) {
  return PaymentsNotifier(
    ref.watch(paymentsRepositoryProvider),
    ref.watch(bookingsRepositoryProvider),
  );
});
