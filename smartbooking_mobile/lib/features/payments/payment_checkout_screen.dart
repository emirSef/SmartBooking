import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/providers/auth_provider.dart';
import '../bookings/providers/bookings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_ui.dart';
import 'models/payment_checkout_models.dart';
import 'providers/payment_checkout_provider.dart';
import 'widgets/payment_checkout_widgets.dart';
import 'widgets/payment_dialogs.dart';

class PaymentCheckoutScreen extends ConsumerStatefulWidget {
  const PaymentCheckoutScreen({
    super.key,
    required this.appointmentId,
  });

  final String appointmentId;

  @override
  ConsumerState<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends ConsumerState<PaymentCheckoutScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(paymentCheckoutProvider(widget.appointmentId).notifier).loadCheckout(),
    );
  }

  Future<void> _handlePay() async {
    final result = await ref.read(paymentCheckoutProvider(widget.appointmentId).notifier).submit();
    if (!mounted || result == null) {
      return;
    }

    switch (result) {
      case CheckoutSubmitResult.stripePaymentSubmitted:
        await showStripePaymentSubmittedDialog(context);
        if (!mounted) {
          return;
        }
        await _finishAndPop();
      case CheckoutSubmitResult.stripeDemoNotice:
        await showStripeDemoNoticeDialog(context);
        if (!mounted) {
          return;
        }
        await ref.read(paymentCheckoutProvider(widget.appointmentId).notifier).loadCheckout();
      case CheckoutSubmitResult.stripeCancelled:
        return;
      case CheckoutSubmitResult.paypalUnavailable:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PayPal payment is not available in demo mode.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _finishAndPop() async {
    ref.read(bookingsProvider.notifier).loadBookings();
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paymentCheckoutProvider(widget.appointmentId));
    final session = ref.watch(authProvider).session;
    final userInitial = (session?.firstName.isNotEmpty ?? false)
        ? session!.firstName[0].toUpperCase()
        : '?';

    return Scaffold(
      backgroundColor: AppTheme.surface,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: PaymentCheckoutHeader(
              userInitial: userInitial,
              onBack: () => context.pop(),
            ),
          ),
          Expanded(
            child: _CheckoutBody(
              appointmentId: widget.appointmentId,
              state: state,
              onRetry: () =>
                  ref.read(paymentCheckoutProvider(widget.appointmentId).notifier).loadCheckout(),
            ),
          ),
          PaymentCheckoutBottomBar(
            totalLabel: formatCheckoutTotal(state.total, state.currency),
            isSubmitting: state.isSubmitting,
            enabled: state.appointment != null && !state.isLoading && state.canPay,
            payLabel: state.canPay ? state.payButtonLabel : 'Already Paid',
            onPay: _handlePay,
          ),
        ],
      ),
    );
  }
}

class _CheckoutBody extends ConsumerWidget {
  const _CheckoutBody({
    required this.appointmentId,
    required this.state,
    required this.onRetry,
  });

  final String appointmentId;
  final PaymentCheckoutState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoading || state.appointment == null) {
      if (state.errorMessage != null && !state.isLoading) {
        return AppErrorState(message: state.errorMessage!, onRetry: onRetry);
      }
      return const AppLoadingState();
    }

    final appointment = state.appointment!;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppointmentSummaryCard(
            appointment: appointment,
            durationMinutes: state.durationMinutes,
          ),
          const SizedBox(height: 14),
          PriceDetailsCard(
            servicePrice: state.servicePrice,
            serviceFee: state.serviceFee,
            discount: state.discount,
            total: state.total,
            currency: state.currency,
            stripeChargeLabel: state.stripeChargeLabel,
          ),
          const SizedBox(height: 18),
          PaymentMethodSection(
            selectedMethod: state.selectedMethod,
            onSelected: ref.read(paymentCheckoutProvider(appointmentId).notifier).selectMethod,
          ),
          const SizedBox(height: 14),
          PaymentStatusInfoCard(statusLabel: state.paymentStatusLabel),
          if (state.errorMessage != null) ...[
            const SizedBox(height: 12),
            AppMessageCard(
              icon: Icons.error_outline,
              message: state.errorMessage!,
            ),
          ],
        ],
      ),
    );
  }
}
