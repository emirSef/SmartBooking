import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/stripe/stripe_config.dart';
import '../../bookings/data/bookings_repository.dart';
import '../../bookings/providers/bookings_provider.dart';
import '../../bookings/models/booking_models.dart';
import '../data/payments_repository.dart';
import '../models/payment_checkout_models.dart';
import '../models/payment_models.dart';
import '../services/stripe_checkout_service.dart';
import 'payments_provider.dart';

final paymentCheckoutProvider = StateNotifierProvider.autoDispose
    .family<PaymentCheckoutNotifier, PaymentCheckoutState, String>((ref, appointmentId) {
  return PaymentCheckoutNotifier(
    appointmentId: appointmentId,
    bookingsRepository: ref.watch(bookingsRepositoryProvider),
    paymentsRepository: ref.watch(paymentsRepositoryProvider),
    stripeCheckoutService: StripeCheckoutService(),
    onPaymentsChanged: () => ref.read(paymentsProvider.notifier).loadPayments(),
  );
});

class PaymentCheckoutState {
  const PaymentCheckoutState({
    this.appointment,
    this.payment,
    this.isLoading = true,
    this.isSubmitting = false,
    this.errorMessage,
    this.selectedMethod = CheckoutPaymentMethod.stripeSandbox,
    this.serviceFee = 0,
    this.discount = 0,
    this.stripeChargedAmount,
    this.stripeChargedCurrency,
    this.stripeExchangeRate,
  });

  final BookingAppointment? appointment;
  final PaymentItem? payment;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final CheckoutPaymentMethod selectedMethod;
  final double serviceFee;
  final double discount;
  final double? stripeChargedAmount;
  final String? stripeChargedCurrency;
  final double? stripeExchangeRate;

  double get servicePrice {
    if (payment != null && payment!.amount > 0) {
      return payment!.amount;
    }
    return appointment?.servicePrice ?? 0;
  }

  String get currency => payment?.currency ?? 'KM';

  double get total => servicePrice + serviceFee - discount;

  String get paymentStatusLabel {
    final status = payment?.statusName ?? appointment?.paymentStatusName;
    if (status == null || status.trim().isEmpty) {
      return 'Unpaid';
    }
    return status;
  }

  bool get hasExistingPayment => payment != null;

  int get durationMinutes {
    final appointment = this.appointment;
    if (appointment == null) {
      return 0;
    }
    return appointment.endAt.difference(appointment.startAt).inMinutes;
  }

  bool get canPay => payment == null || payment!.canAttemptPayment;

  String get payButtonLabel {
    if (payment?.isRefunded == true) {
      return 'Pay Again';
    }
    if (payment?.isFailed == true) {
      return 'Retry Payment';
    }
    return 'Pay Now';
  }

  bool get hasStripeForeignCharge {
    if (payment?.hasForeignCharge == true) {
      return true;
    }
    return stripeChargedAmount != null &&
        stripeChargedCurrency != null &&
        stripeChargedCurrency!.trim().isNotEmpty &&
        stripeChargedCurrency!.toUpperCase() != currency.toUpperCase();
  }

  String? get stripeChargeLabel {
    final chargedAmount = payment?.chargedAmount ?? stripeChargedAmount;
    final chargedCurrency = payment?.chargedCurrency ?? stripeChargedCurrency;
    if (chargedAmount == null || chargedCurrency == null) {
      return null;
    }
    if (chargedCurrency.toUpperCase() == currency.toUpperCase()) {
      return null;
    }
    return '${chargedAmount.toStringAsFixed(2)} ${chargedCurrency.toUpperCase()}';
  }

  PaymentCheckoutState copyWith({
    BookingAppointment? appointment,
    PaymentItem? payment,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    CheckoutPaymentMethod? selectedMethod,
    double? serviceFee,
    double? discount,
    double? stripeChargedAmount,
    String? stripeChargedCurrency,
    double? stripeExchangeRate,
    bool clearError = false,
    bool clearPayment = false,
    bool clearStripeCharge = false,
  }) {
    return PaymentCheckoutState(
      appointment: appointment ?? this.appointment,
      payment: clearPayment ? null : (payment ?? this.payment),
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedMethod: selectedMethod ?? this.selectedMethod,
      serviceFee: serviceFee ?? this.serviceFee,
      discount: discount ?? this.discount,
      stripeChargedAmount:
          clearStripeCharge ? null : (stripeChargedAmount ?? this.stripeChargedAmount),
      stripeChargedCurrency:
          clearStripeCharge ? null : (stripeChargedCurrency ?? this.stripeChargedCurrency),
      stripeExchangeRate:
          clearStripeCharge ? null : (stripeExchangeRate ?? this.stripeExchangeRate),
    );
  }
}

class PaymentCheckoutNotifier extends StateNotifier<PaymentCheckoutState> {
  PaymentCheckoutNotifier({
    required this.appointmentId,
    required BookingsRepository bookingsRepository,
    required PaymentsRepository paymentsRepository,
    required StripeCheckoutService stripeCheckoutService,
    required VoidCallback onPaymentsChanged,
  })  : _bookingsRepository = bookingsRepository,
        _paymentsRepository = paymentsRepository,
        _stripeCheckoutService = stripeCheckoutService,
        _onPaymentsChanged = onPaymentsChanged,
        super(const PaymentCheckoutState());

  final String appointmentId;
  final BookingsRepository _bookingsRepository;
  final PaymentsRepository _paymentsRepository;
  final StripeCheckoutService _stripeCheckoutService;
  final VoidCallback _onPaymentsChanged;

  Future<void> loadCheckout() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final appointment = await _bookingsRepository.getById(appointmentId);
      final payment = await _paymentsRepository.getByAppointmentId(appointmentId);

      state = state.copyWith(
        appointment: appointment,
        payment: payment,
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

  void selectMethod(CheckoutPaymentMethod method) {
    state = state.copyWith(selectedMethod: method, clearError: true);
  }

  Future<CheckoutSubmitResult?> submit() async {
    if (state.isSubmitting || state.appointment == null || !state.canPay) {
      return null;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      switch (state.selectedMethod) {
        case CheckoutPaymentMethod.paypal:
          state = state.copyWith(isSubmitting: false);
          return CheckoutSubmitResult.paypalUnavailable;
        case CheckoutPaymentMethod.stripeSandbox:
          return await _submitStripePayment();
      }
    } on StripeCheckoutCancelledException {
      state = state.copyWith(isSubmitting: false);
      return CheckoutSubmitResult.stripeCancelled;
    } on StripeCheckoutException catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.message,
      );
      if (PaymentDemoMessages.isStripeNotConfiguredError(error.message)) {
        return CheckoutSubmitResult.stripeDemoNotice;
      }
      return null;
    } on ApiException catch (error) {
      if (PaymentDemoMessages.isStripeNotConfiguredError(error.message)) {
        await _reloadPayment();
        _onPaymentsChanged();
        state = state.copyWith(isSubmitting: false);
        return CheckoutSubmitResult.stripeDemoNotice;
      }
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.message,
      );
      return null;
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Unable to complete payment. Please try again.',
      );
      return null;
    }
  }

  Future<CheckoutSubmitResult> _submitStripePayment() async {
    if (!StripeConfig.isConfigured) {
      state = state.copyWith(isSubmitting: false);
      return CheckoutSubmitResult.stripeDemoNotice;
    }

    if (!StripeConfig.isInitialized) {
      final initialized = await StripeConfig.initialize();
      if (!initialized) {
        state = state.copyWith(isSubmitting: false);
        return CheckoutSubmitResult.stripeDemoNotice;
      }
    }

    await _ensurePaymentExists();

    final intent = await _paymentsRepository.createStripePaymentIntent(appointmentId);
    state = state.copyWith(
      stripeChargedAmount: intent.chargedAmount,
      stripeChargedCurrency: intent.stripeCurrency,
      stripeExchangeRate: intent.exchangeRate,
    );
    await _reloadPayment();

    await _stripeCheckoutService.presentPaymentSheet(
      clientSecret: intent.clientSecret,
      merchantName: 'SmartBooking',
    );

    final paymentId = state.payment?.id ?? intent.paymentId;
    await _paymentsRepository.verifyStripePayment(paymentId);
    await _reloadPayment();
    _onPaymentsChanged();
    state = state.copyWith(isSubmitting: false);
    return CheckoutSubmitResult.stripePaymentSubmitted;
  }

  Future<void> _ensurePaymentExists() async {
    if (state.payment != null) {
      return;
    }

    try {
      final payment = await _paymentsRepository.createPayment(appointmentId);
      state = state.copyWith(payment: payment);
    } on ApiException catch (error) {
      final message = error.message.toLowerCase();
      if (message.contains('already exists')) {
        await _reloadPayment();
        return;
      }
      rethrow;
    }
  }

  Future<void> _reloadPayment() async {
    final payment = await _paymentsRepository.getByAppointmentId(appointmentId);
    if (payment != null) {
      state = state.copyWith(payment: payment);
    }
  }
}
