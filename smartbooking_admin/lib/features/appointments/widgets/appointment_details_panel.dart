import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_views.dart';
import '../models/appointment_models.dart';
import 'appointment_status_chip.dart';
import 'payment_status_chip.dart';

String _paymentAmountSummary(AppointmentDetails details) {
  final displayCurrency = details.paymentCurrency ?? 'KM';
  final displayAmount = CurrencyFormatter.format(
    details.paymentAmount!,
    currency: displayCurrency,
  );

  if (!details.hasForeignStripeCharge) {
    return displayAmount;
  }

  final charged = CurrencyFormatter.format(
    details.paymentChargedAmount!,
    currency: details.paymentChargedCurrency,
  );
  final rate = details.paymentExchangeRate?.toStringAsFixed(4) ?? '—';
  return '$displayAmount\nCharged: $charged (rate $rate $displayCurrency per 1 ${details.paymentChargedCurrency})';
}

class AppointmentDetailsPanel extends StatelessWidget {
  const AppointmentDetailsPanel({
    super.key,
    required this.details,
    required this.isLoading,
    required this.isActionInProgress,
    required this.onClose,
    required this.onConfirm,
    required this.onAssignTechnician,
    required this.onCancel,
    required this.onReschedule,
    required this.onMarkCompleted,
    required this.onRefund,
  });

  final AppointmentDetails? details;
  final bool isLoading;
  final bool isActionInProgress;
  final VoidCallback onClose;
  final VoidCallback onConfirm;
  final VoidCallback onAssignTechnician;
  final VoidCallback onCancel;
  final VoidCallback onReschedule;
  final VoidCallback onMarkCompleted;
  final VoidCallback onRefund;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 8, 18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryBlue.withValues(alpha: 0.08),
                  AppTheme.accentPurple.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: const Border(
                bottom: BorderSide(color: AppTheme.borderLight),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appointment Details',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (details != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${details!.id}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textMuted,
                                fontSize: 12,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Close details',
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const LoadingView(message: 'Loading details...')
                : details == null
                    ? Center(
                        child: Text(
                          'Select an appointment to view details.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textMuted,
                              ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                _CustomerAvatar(name: details!.customerName),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        details!.customerName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        details!.customerEmail,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppTheme.textMuted,
                                              fontSize: 13,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                AppointmentStatusChip(
                                  statusId: details!.appointmentStatusId,
                                  label: details!.appointmentStatusName,
                                ),
                                PaymentStatusChip(
                                  statusName: details!.paymentStatusName,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: _MiniInfoCard(
                                    icon: Icons.calendar_today_outlined,
                                    label: 'Date',
                                    value: DateFormat('MMM d, yyyy')
                                        .format(details!.startAt.toLocal()),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _MiniInfoCard(
                                    icon: Icons.schedule_outlined,
                                    label: 'Time',
                                    value:
                                        '${DateFormat('HH:mm').format(details!.startAt.toLocal())} - ${DateFormat('HH:mm').format(details!.endAt.toLocal())}',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _SectionCard(
                              icon: Icons.handyman_outlined,
                              title: 'Service',
                              subtitle: details!.serviceName,
                              trailing: CurrencyFormatter.format(details!.servicePrice),
                            ),
                            if (details!.paymentMethodName != null &&
                                details!.paymentMethodName!.trim().isNotEmpty) ...[
                              const SizedBox(height: 12),
                              _SectionCard(
                                icon: Icons.payments_outlined,
                                title: 'Payment Method',
                                subtitle: details!.paymentMethodName!,
                              ),
                            ],
                            if (details!.paymentAmount != null) ...[
                              const SizedBox(height: 12),
                              _SectionCard(
                                icon: Icons.receipt_long_outlined,
                                title: 'Payment Amount',
                                subtitle: _paymentAmountSummary(details!),
                              ),
                            ],
                            if (details!.paymentHistory.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              _PaymentHistorySection(history: details!.paymentHistory),
                            ],
                            const SizedBox(height: 12),
                            _SectionCard(
                              icon: Icons.engineering_outlined,
                              title: 'Assigned Technician',
                              subtitle: details!.hasTechnician
                                  ? details!.technicianName!
                                  : 'No technician assigned',
                            ),
                            const SizedBox(height: 12),
                            _SectionCard(
                              icon: Icons.notes_outlined,
                              title: 'Internal Notes',
                              subtitle: (details!.notes == null ||
                                      details!.notes!.trim().isEmpty)
                                  ? 'No notes provided.'
                                  : details!.notes!,
                              multiline: true,
                            ),
                            if (details!.cancellationReason != null &&
                                details!.cancellationReason!.trim().isNotEmpty) ...[
                              const SizedBox(height: 12),
                              _SectionCard(
                                icon: Icons.info_outline,
                                title: 'Cancellation Reason',
                                subtitle: details!.cancellationReason!,
                                multiline: true,
                              ),
                            ],
                            const SizedBox(height: 20),
                            Text(
                              'Actions',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 12),
                            ..._buildActions(context),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActions(BuildContext context) {
    final appointment = details!;
    final widgets = <Widget>[];

    void addGap() {
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: 10));
      }
    }

    final isPending =
        appointment.appointmentStatusId == AppointmentStatuses.pending;
    final isConfirmed =
        appointment.appointmentStatusId == AppointmentStatuses.confirmed;
    final isInProgress =
        appointment.appointmentStatusId == AppointmentStatuses.inProgress;
    final isTerminal =
        appointment.appointmentStatusId == AppointmentStatuses.completed ||
            appointment.appointmentStatusId == AppointmentStatuses.cancelled;

    if (isPending) {
      addGap();
      widgets.add(
        FilledButton.icon(
          onPressed: isActionInProgress ? null : onConfirm,
          icon: const Icon(Icons.check_circle_outline, size: 18),
          label: Text(
            appointment.hasTechnician
                ? 'Confirm Appointment'
                : 'Assign & Confirm',
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
          ),
        ),
      );
    }

    if ((isPending && appointment.hasTechnician) || isConfirmed) {
      addGap();
      widgets.add(
        OutlinedButton.icon(
          onPressed: isActionInProgress ? null : onAssignTechnician,
          icon: const Icon(Icons.swap_horiz_rounded, size: 18),
          label: const Text('Change Technician'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
          ),
        ),
      );
    }

    if (isInProgress) {
      addGap();
      widgets.add(
        FilledButton.icon(
          onPressed: isActionInProgress ? null : onMarkCompleted,
          icon: const Icon(Icons.task_alt_outlined, size: 18),
          label: const Text('Mark as Completed'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
          ),
        ),
      );
    }

    if (!isTerminal) {
      addGap();
      widgets.add(
        OutlinedButton.icon(
          onPressed: isActionInProgress ? null : onReschedule,
          icon: const Icon(Icons.event_repeat_outlined, size: 18),
          label: const Text('Reschedule'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
          ),
        ),
      );
    }

    if (appointment.canRefundPayment) {
      addGap();
      widgets.add(
        OutlinedButton.icon(
          onPressed: isActionInProgress ? null : onRefund,
          icon: const Icon(Icons.replay_outlined, size: 18),
          label: Text(
            appointment.isStripePayment ? 'Refund via Stripe' : 'Refund Payment',
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFDC2626),
            side: const BorderSide(color: Color(0xFFDC2626)),
            minimumSize: const Size.fromHeight(44),
          ),
        ),
      );
    }

    if (appointment.canCancel) {
      addGap();
      widgets.add(
        OutlinedButton.icon(
          onPressed: isActionInProgress ? null : onCancel,
          icon: const Icon(Icons.cancel_outlined, size: 18),
          label: const Text('Cancel'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.danger,
            side: const BorderSide(color: AppTheme.danger),
            minimumSize: const Size.fromHeight(44),
          ),
        ),
      );
    }

    if (widgets.isEmpty) {
      widgets.add(
        Text(
          'No actions available for this appointment.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textMuted,
              ),
        ),
      );
    }

    return widgets;
  }
}

class _CustomerAvatar extends StatelessWidget {
  const _CustomerAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initials = _initials(name);

    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    );
  }

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

class _PaymentHistorySection extends StatelessWidget {
  const _PaymentHistorySection({required this.history});

  final List<AppointmentPaymentHistoryItem> history;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment History',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          ...history.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PaymentHistoryTile(item: item),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentHistoryTile extends StatelessWidget {
  const _PaymentHistoryTile({required this.item});

  final AppointmentPaymentHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final amount = CurrencyFormatter.format(item.amount, currency: item.currency);
    final charged = item.chargedAmount != null &&
            item.chargedCurrency != null &&
            item.chargedCurrency!.toUpperCase() != item.currency.toUpperCase()
        ? '\nCharged: ${CurrencyFormatter.format(item.chargedAmount!, currency: item.chargedCurrency)}'
        : '';

    final lines = <String>[
      '$amount · ${item.paymentStatusName} · ${item.paymentMethodName}',
      if (item.transactionReference != null && item.transactionReference!.trim().isNotEmpty)
        'Reference: ${item.transactionReference}',
      if (item.paidAt != null)
        'Paid: ${DateFormat('MMM d, yyyy HH:mm').format(item.paidAt!.toLocal())}',
      if (item.refundedAt != null)
        'Refunded: ${DateFormat('MMM d, yyyy HH:mm').format(item.refundedAt!.toLocal())}',
      if (item.refundReason != null && item.refundReason!.trim().isNotEmpty)
        'Refund reason: ${item.refundReason}',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Text(
        '${lines.join('\n')}$charged',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _MiniInfoCard extends StatelessWidget {
  const _MiniInfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryBlue),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.multiline = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailing;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppTheme.primaryBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                        letterSpacing: 0.4,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: multiline ? 1.45 : 1.2,
                      ),
                ),
              ],
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryBlue,
                  ),
            ),
        ],
      ),
    );
  }
}
