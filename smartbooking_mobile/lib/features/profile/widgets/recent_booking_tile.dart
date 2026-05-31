import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_ui.dart';
import '../../bookings/models/booking_models.dart';
import '../utils/profile_formatters.dart';

class RecentBookingTile extends StatelessWidget {
  const RecentBookingTile({
    super.key,
    required this.booking,
  });

  final BookingAppointment booking;

  IconData get _serviceIcon {
    final name = booking.serviceName.toLowerCase();
    if (name.contains('repair') || name.contains('fix')) {
      return Icons.build_outlined;
    }
    if (name.contains('maintenance') || name.contains('service')) {
      return Icons.settings_outlined;
    }
    if (name.contains('diagnostic') || name.contains('pc') || name.contains('computer')) {
      return Icons.laptop_mac_outlined;
    }
    return Icons.event_note_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(_serviceIcon, color: AppTheme.primaryBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.serviceName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  ProfileFormatters.formatBookingDateTime(booking.startAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppStatusChip.appointment(
            booking.statusId,
            booking.statusName.toUpperCase(),
          ),
        ],
      ),
    );
  }
}
