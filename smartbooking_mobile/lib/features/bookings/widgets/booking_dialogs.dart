import 'package:flutter/material.dart';

import '../../../core/formatters/display_formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../models/booking_models.dart';

Future<void> showBookingDetailsDialog(
  BuildContext context,
  BookingAppointment appointment, {
  VoidCallback? onPay,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(appointment.serviceName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailLine(label: 'Status', value: appointment.statusName),
              _DetailLine(
                label: 'Date',
                value: DateTimeFormatter.formatDate(appointment.startAt),
              ),
              _DetailLine(
                label: 'Time',
                value: DateTimeFormatter.formatTimeRange(
                  appointment.startAt,
                  appointment.endAt,
                ),
              ),
              _DetailLine(label: 'Technician', value: appointment.technicianLabel),
              if (appointment.paymentStatusName != null &&
                  appointment.paymentStatusName!.trim().isNotEmpty)
                _DetailLine(label: 'Payment', value: appointment.paymentStatusName!),
              if (appointment.servicePrice != null)
                _DetailLine(
                  label: 'Price',
                  value: CurrencyFormatter.formatFixed(appointment.servicePrice!),
                ),
              if (appointment.notes != null && appointment.notes!.trim().isNotEmpty)
                _DetailLine(label: 'Notes', value: appointment.notes!.trim()),
            ],
          ),
        ),
        actions: [
          if (appointment.canPay && onPay != null)
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onPay();
              },
              style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
              child: const Text('Pay Now'),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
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

Future<bool?> showCancelBookingDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
        title: const Text('Cancel appointment?'),
        content: Text(
          'Are you sure you want to cancel this appointment? This action cannot be undone.',
          style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.45,
              ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep appointment'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Cancel booking'),
          ),
        ],
      );
    },
  );
}

void showReviewPlaceholderSnackBar(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Reviews will be available soon.'),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
