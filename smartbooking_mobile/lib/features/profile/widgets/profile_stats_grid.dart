import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/profile_models.dart';

class ProfileStatsGrid extends StatelessWidget {
  const ProfileStatsGrid({
    super.key,
    required this.stats,
    this.isLoading = false,
  });

  final ProfileStats stats;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.55,
      children: [
        _StatCard(
          icon: Icons.event_note_outlined,
          label: 'Total Bookings',
          value: isLoading ? '—' : '${stats.totalBookings}',
          iconColor: AppTheme.primaryBlue,
        ),
        _StatCard(
          icon: Icons.check_circle_outline_rounded,
          label: 'Completed',
          value: isLoading ? '—' : '${stats.completed}',
          iconColor: AppTheme.success,
        ),
        _StatCard(
          icon: Icons.pending_actions_outlined,
          label: 'Pending',
          value: isLoading ? '—' : '${stats.pending}',
          iconColor: const Color(0xFFB45309),
        ),
        _StatCard(
          icon: Icons.payments_outlined,
          label: 'Paid',
          value: isLoading ? '—' : '${stats.paid}',
          iconColor: AppTheme.accentPurple,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const Spacer(),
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
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
          ),
        ],
      ),
    );
  }
}
