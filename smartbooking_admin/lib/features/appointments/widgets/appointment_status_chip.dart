import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/appointment_models.dart';

class AppointmentStatusChip extends StatelessWidget {
  const AppointmentStatusChip({
    super.key,
    required this.statusId,
    required this.label,
  });

  final int statusId;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsForStatus(statusId);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colors.foreground.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: colors.foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: TextStyle(
                color: colors.foreground,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _StatusColors _colorsForStatus(int statusId) {
    switch (statusId) {
      case AppointmentStatuses.pending:
        return const _StatusColors(
          background: AppTheme.warningBg,
          foreground: AppTheme.warning,
        );
      case AppointmentStatuses.confirmed:
        return const _StatusColors(
          background: AppTheme.infoBg,
          foreground: AppTheme.primaryBlue,
        );
      case AppointmentStatuses.inProgress:
        return const _StatusColors(
          background: Color(0xFFEDE9FE),
          foreground: AppTheme.accentPurple,
        );
      case AppointmentStatuses.completed:
        return const _StatusColors(
          background: AppTheme.successBg,
          foreground: AppTheme.success,
        );
      case AppointmentStatuses.cancelled:
        return const _StatusColors(
          background: AppTheme.dangerBg,
          foreground: AppTheme.danger,
        );
      default:
        return const _StatusColors(
          background: Color(0xFFF1F5F9),
          foreground: AppTheme.textSecondary,
        );
    }
  }
}

class _StatusColors {
  const _StatusColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}
