import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/appointments/appointments_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/reference_data/reference_data_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/reviews/reviews_screen.dart';
import '../../features/services/services_screen.dart';
import '../../features/users/users_screen.dart';
import 'admin_shell.dart';

class AdminHomeShell extends ConsumerWidget {
  const AdminHomeShell({
    super.key,
    required this.child,
    required this.selectedIndex,
  });

  final Widget child;
  final int selectedIndex;

  static const titles = [
    'Dashboard',
    'Appointments Management',
    'Services Management',
    'Reports & Analytics',
    'Reference Data',
    'Users & Technicians',
    'Review Moderation',
    'Notifications',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).session;

    return AdminShell(
      title: titles[selectedIndex],
      selectedIndex: selectedIndex,
      userName: session?.fullName ?? 'Admin',
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            context.go('/dashboard');
          case 1:
            context.go('/appointments');
          case 2:
            context.go('/services');
          case 3:
            context.go('/reports');
          case 4:
            context.go('/reference-data');
          case 5:
            context.go('/users');
          case 6:
            context.go('/reviews');
          case 7:
            context.go('/notifications');
        }
      },
      onLogout: () async {
        await ref.read(authProvider.notifier).logout();
        if (context.mounted) {
          context.go('/login');
        }
      },
      child: child,
    );
  }
}

class DashboardShellPage extends StatelessWidget {
  const DashboardShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminHomeShell(
      selectedIndex: 0,
      child: DashboardScreen(),
    );
  }
}

class AppointmentsShellPage extends StatelessWidget {
  const AppointmentsShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminHomeShell(
      selectedIndex: 1,
      child: AppointmentsScreen(),
    );
  }
}

class ServicesShellPage extends StatelessWidget {
  const ServicesShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminHomeShell(
      selectedIndex: 2,
      child: ServicesScreen(),
    );
  }
}

class ReportsShellPage extends StatelessWidget {
  const ReportsShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminHomeShell(
      selectedIndex: 3,
      child: ReportsScreen(),
    );
  }
}

class ReferenceDataShellPage extends StatelessWidget {
  const ReferenceDataShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminHomeShell(
      selectedIndex: 4,
      child: ReferenceDataScreen(),
    );
  }
}

class UsersShellPage extends StatelessWidget {
  const UsersShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminHomeShell(
      selectedIndex: 5,
      child: UsersScreen(),
    );
  }
}

class ReviewsShellPage extends StatelessWidget {
  const ReviewsShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminHomeShell(
      selectedIndex: 6,
      child: ReviewsScreen(),
    );
  }
}

class NotificationsShellPage extends StatelessWidget {
  const NotificationsShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminHomeShell(
      selectedIndex: 7,
      child: NotificationsScreen(),
    );
  }
}
