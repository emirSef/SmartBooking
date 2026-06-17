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

class ReviewSubmission {
  const ReviewSubmission({required this.rating, this.comment});

  final int rating;
  final String? comment;
}

/// Collects a 1-5 star rating and an optional comment for a completed booking.
Future<ReviewSubmission?> showReviewDialog(
  BuildContext context,
  BookingAppointment appointment,
) {
  return showDialog<ReviewSubmission>(
    context: context,
    builder: (dialogContext) => _ReviewDialog(appointment: appointment),
  );
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog({required this.appointment});

  final BookingAppointment appointment;

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _commentController = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
      title: const Text('Rate this service'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.appointment.serviceName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starValue = index + 1;
                return IconButton(
                  onPressed: () => setState(() => _rating = starValue),
                  iconSize: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    starValue <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: starValue <= _rating ? Colors.amber : AppTheme.textMuted,
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _commentController,
              maxLines: 3,
              maxLength: 1000,
              decoration: const InputDecoration(
                labelText: 'Comment (optional)',
                hintText: 'Share your experience...',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            ReviewSubmission(
              rating: _rating,
              comment: _commentController.text,
            ),
          ),
          style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
          child: const Text('Submit Review'),
        ),
      ],
    );
  }
}
