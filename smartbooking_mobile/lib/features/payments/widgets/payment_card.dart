import 'package:flutter/material.dart';

import '../../../core/formatters/display_formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_ui.dart';
import '../models/payment_models.dart';

class PaymentCard extends StatelessWidget {
  const PaymentCard({
    super.key,
    required this.payment,
    required this.isBusy,
    required this.onViewDetails,
    required this.onPayNow,
  });

  final PaymentItem payment;
  final bool isBusy;
  final VoidCallback onViewDetails;
  final VoidCallback onPayNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(color: AppTheme.borderLight),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      payment.serviceName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppStatusChip.payment(payment.statusId, payment.statusName),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                CurrencyFormatter.formatFixed(payment.amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.accentPurple,
                ),
              ),
              if (payment.formattedChargedAmount != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Charged: ${payment.formattedChargedAmount}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _InfoRow(icon: Icons.payments_outlined, label: payment.methodName),
              if (payment.appointmentStartAt != null) ...[
                const SizedBox(height: 6),
                _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: DateTimeFormatter.formatDate(payment.appointmentStartAt!),
                ),
                const SizedBox(height: 6),
                _InfoRow(
                  icon: Icons.schedule_outlined,
                  label: payment.appointmentEndAt != null
                      ? DateTimeFormatter.formatTimeRange(
                          payment.appointmentStartAt!,
                          payment.appointmentEndAt!,
                        )
                      : DateTimeFormatter.formatTime(payment.appointmentStartAt!),
                ),
              ],
              if (payment.transactionReference != null &&
                  payment.transactionReference!.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                _InfoRow(
                  icon: Icons.receipt_long_outlined,
                  label: payment.transactionReference!,
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: isBusy ? null : onViewDetails,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryBlue,
                      side: const BorderSide(color: AppTheme.primaryBlue),
                    ),
                    child: const Text('View Details'),
                  ),
                  if (payment.canAttemptPayment)
                    FilledButton(
                      onPressed: isBusy ? null : onPayNow,
                      style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
                      child: Text(payment.canPayAgain ? 'Pay Again' : 'Pay Now'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.35,
                ),
          ),
        ),
      ],
    );
  }
}
