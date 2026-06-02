import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_ui.dart';
import '../../../shared/widgets/user_avatar.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({
    super.key,
    required this.firstName,
  });

  final String firstName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initial = firstName.isNotEmpty ? firstName[0].toUpperCase() : '?';

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, 12, 12),
      child: Row(
        children: [
          const AppBrandLogo(size: 20),
          const SizedBox(width: 10),
          Text(
            'SmartBooking',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.accentPurple,
                  letterSpacing: -0.3,
                ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications coming soon.')),
              );
            },
            icon: const Icon(Icons.notifications_none_rounded),
            color: AppTheme.textPrimary,
            visualDensity: VisualDensity.compact,
          ),
          UserAvatar(
            initial: initial,
            radius: 18,
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
