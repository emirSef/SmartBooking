import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/app_ui.dart';
import 'models/payment_models.dart';
import 'providers/payments_provider.dart';
import 'widgets/payment_card.dart';
import 'widgets/payment_dialogs.dart';
import 'widgets/payments_filter_chips.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(paymentsProvider.notifier).loadPayments());
  }

  Future<void> _refresh() {
    return ref.read(paymentsProvider.notifier).loadPayments();
  }

  Future<void> _handleViewDetails(PaymentItem payment) async {
    try {
      final details = await ref.read(paymentsRepositoryProvider).getById(payment.id);
      if (!mounted) {
        return;
      }

      final enriched = details.copyWithAppointment(
        appointmentStartAt: payment.appointmentStartAt,
        appointmentEndAt: payment.appointmentEndAt,
      );

      await showPaymentDetailsDialog(context, enriched);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handlePayNow(PaymentItem payment) {
    context.push('/payment/${payment.appointmentId}').then((_) {
      if (mounted) {
        ref.read(paymentsProvider.notifier).loadPayments();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paymentsProvider);
    final filtered = state.filteredPayments;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppPageTitle(title: 'Payments'),
            const SizedBox(height: AppSpacing.section),
            PaymentsFilterChips(
              selected: state.filter,
              onSelected: ref.read(paymentsProvider.notifier).setFilter,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _PaymentsBody(
                state: state,
                filtered: filtered,
                onRefresh: _refresh,
                onRetry: _refresh,
                onViewDetails: _handleViewDetails,
                onPayNow: _handlePayNow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentsBody extends StatelessWidget {
  const _PaymentsBody({
    required this.state,
    required this.filtered,
    required this.onRefresh,
    required this.onRetry,
    required this.onViewDetails,
    required this.onPayNow,
  });

  final PaymentsState state;
  final List<PaymentItem> filtered;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onRetry;
  final Future<void> Function(PaymentItem) onViewDetails;
  final void Function(PaymentItem) onPayNow;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && state.payments.isEmpty) {
      return const AppLoadingState();
    }

    if (state.errorMessage != null && state.payments.isEmpty) {
      return AppErrorState(message: state.errorMessage!, onRetry: onRetry);
    }

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            AppEmptyState(
              message: "You don't have any payments yet.",
              icon: Icons.payments_outlined,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final payment = filtered[index];
          return PaymentCard(
            payment: payment,
            isBusy: false,
            onViewDetails: () => onViewDetails(payment),
            onPayNow: () => onPayNow(payment),
          );
        },
      ),
    );
  }
}
