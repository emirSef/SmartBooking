import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class NotificationSettingsCard extends StatelessWidget {
  const NotificationSettingsCard({
    super.key,
    required this.appointmentReminders,
    required this.paymentNotifications,
    required this.aiRecommendations,
    required this.onAppointmentRemindersChanged,
    required this.onPaymentNotificationsChanged,
    required this.onAiRecommendationsChanged,
  });

  final bool appointmentReminders;
  final bool paymentNotifications;
  final bool aiRecommendations;
  final ValueChanged<bool> onAppointmentRemindersChanged;
  final ValueChanged<bool> onPaymentNotificationsChanged;
  final ValueChanged<bool> onAiRecommendationsChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Notifications',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          _NotificationToggle(
            title: 'Appointment reminders',
            subtitle: 'Get notified before your booking',
            value: appointmentReminders,
            onChanged: onAppointmentRemindersChanged,
          ),
          const Divider(height: 24, color: AppTheme.borderLight),
          _NotificationToggle(
            title: 'Payment notifications',
            subtitle: 'Receipts and billing updates',
            value: paymentNotifications,
            onChanged: onPaymentNotificationsChanged,
          ),
          const Divider(height: 24, color: AppTheme.borderLight),
          _NotificationToggle(
            title: 'AI recommendations',
            subtitle: 'Suggestions based on your devices',
            value: aiRecommendations,
            onChanged: onAiRecommendationsChanged,
          ),
        ],
      ),
    );
  }
}

class _NotificationToggle extends StatelessWidget {
  const _NotificationToggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textMuted,
                      height: 1.35,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppTheme.primaryBlue.withValues(alpha: 0.5),
          activeThumbColor: AppTheme.primaryBlue,
        ),
      ],
    );
  }
}
