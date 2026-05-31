import 'package:flutter/material.dart';
import '../../../core/formatters/display_formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_ui.dart';
import '../models/booking_models.dart';

class BookingAppointmentCard extends StatelessWidget {
  const BookingAppointmentCard({
    super.key,
    required this.appointment,
    required this.isBusy,
    required this.onViewDetails,
    required this.onCancel,
    required this.onReview,
    required this.onPay,
  });

  final BookingAppointment appointment;
  final bool isBusy;
  final VoidCallback onViewDetails;
  final VoidCallback onCancel;
  final VoidCallback onReview;
  final VoidCallback onPay;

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
                      appointment.serviceName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppStatusChip.appointment(appointment.statusId, appointment.statusName),
                ],
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: DateTimeFormatter.formatDate(appointment.startAt),
              ),
              const SizedBox(height: 6),
              _InfoRow(
                icon: Icons.schedule_outlined,
                label: DateTimeFormatter.formatTimeRange(
                  appointment.startAt,
                  appointment.endAt,
                ),
              ),
              const SizedBox(height: 6),
              _InfoRow(
                icon: Icons.engineering_outlined,
                label: appointment.technicianLabel,
              ),
              if (appointment.paymentStatusName != null &&
                  appointment.paymentStatusName!.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                _InfoRow(
                  icon: Icons.payments_outlined,
                  label: appointment.paymentStatusName!,
                ),
              ],
              if (appointment.servicePrice != null) ...[
                const SizedBox(height: 6),
                _InfoRow(
                  icon: Icons.sell_outlined,
                  label: CurrencyFormatter.formatFixed(appointment.servicePrice!),
                ),
              ],
              if (appointment.notes != null && appointment.notes!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  appointment.notes!.trim(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _ActionRow(
                appointment: appointment,
                isBusy: isBusy,
                onViewDetails: onViewDetails,
                onCancel: onCancel,
                onReview: onReview,
                onPay: onPay,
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

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.appointment,
    required this.isBusy,
    required this.onViewDetails,
    required this.onCancel,
    required this.onReview,
    required this.onPay,
  });

  final BookingAppointment appointment;
  final bool isBusy;
  final VoidCallback onViewDetails;
  final VoidCallback onCancel;
  final VoidCallback onReview;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final showViewDetails =
        appointment.statusId == AppointmentStatuses.pending ||
            appointment.statusId == AppointmentStatuses.confirmed;
    final showCancel = appointment.canCancel;
    final showReview = appointment.canReview;
    final showPay = appointment.canPay;

    if (!showViewDetails && !showCancel && !showReview && !showPay) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (showViewDetails)
          OutlinedButton(
            onPressed: isBusy ? null : onViewDetails,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryBlue,
              side: const BorderSide(color: AppTheme.primaryBlue),
            ),
            child: const Text('View Details'),
          ),
        if (showPay)
          FilledButton(
            onPressed: isBusy ? null : onPay,
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
            child: const Text('Pay Now'),
          ),
        if (showCancel)
          TextButton(
            onPressed: isBusy ? null : onCancel,
            style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
            child: const Text('Cancel'),
          ),
        if (showReview)
          FilledButton(
            onPressed: isBusy ? null : onReview,
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentPurple),
            child: const Text('Review'),
          ),
      ],
    );
  }
}
