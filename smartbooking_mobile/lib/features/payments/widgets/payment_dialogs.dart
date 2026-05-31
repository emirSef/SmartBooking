import 'package:flutter/material.dart';

import '../../../core/formatters/display_formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../models/payment_models.dart';

Future<void> showPaymentDetailsDialog(
  BuildContext context,
  PaymentItem payment,
) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
        title: Text(payment.serviceName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailLine(label: 'Amount', value: payment.formattedAmount),
              _DetailLine(label: 'Status', value: payment.statusName),
              _DetailLine(label: 'Method', value: payment.methodName),
              if (payment.appointmentStartAt != null)
                _DetailLine(
                  label: 'Appointment date',
                  value: DateTimeFormatter.formatDate(payment.appointmentStartAt!),
                ),
              if (payment.appointmentStartAt != null)
                _DetailLine(
                  label: 'Appointment time',
                  value: payment.appointmentEndAt != null
                      ? DateTimeFormatter.formatTimeRange(
                          payment.appointmentStartAt!,
                          payment.appointmentEndAt!,
                        )
                      : DateTimeFormatter.formatTime(payment.appointmentStartAt!),
                ),
              if (payment.transactionReference != null &&
                  payment.transactionReference!.trim().isNotEmpty)
                _DetailLine(label: 'Reference', value: payment.transactionReference!),
              _DetailLine(
                label: 'Created',
                value: DateTimeFormatter.formatDate(payment.createdAt),
              ),
              if (payment.paidAt != null)
                _DetailLine(
                  label: 'Paid',
                  value: DateTimeFormatter.formatDate(payment.paidAt!),
                ),
              if (payment.failureReason != null && payment.failureReason!.trim().isNotEmpty)
                _DetailLine(label: 'Failure reason', value: payment.failureReason!),
              if (payment.refundReason != null && payment.refundReason!.trim().isNotEmpty)
                _DetailLine(label: 'Refund reason', value: payment.refundReason!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

Future<void> showStripePaymentSubmittedDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
        icon: Icon(Icons.check_circle_outline, color: AppTheme.success, size: 48),
        title: const Text('Payment submitted'),
        content: const Text(
          'Payment submitted successfully. Waiting for confirmation. '
          'Your payment status will update to Paid once verified by the server.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}

Future<void> showStripeDemoNoticeDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: Icon(
          Icons.info_outline_rounded,
          color: AppTheme.primaryBlue.withValues(alpha: 0.9),
        ),
        title: const Text('Stripe not configured'),
        content: const Text(PaymentDemoMessages.stripeNotConfigured),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  height: 1.35,
                ),
          ),
        ],
      ),
    );
  }
}
