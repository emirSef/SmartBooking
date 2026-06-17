import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/technician_appointments/technician_appointments_screen.dart';
import 'admin_shell.dart';

class TechnicianHomeShell extends ConsumerWidget {
  const TechnicianHomeShell({
    super.key,
    required this.child,
    this.selectedIndex = 0,
  });

  final Widget child;
  final int selectedIndex;

  static const destinations = [
    ShellNavItem(icon: Icons.event_note_outlined, label: 'My Appointments'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).session;

    return AdminShell(
      title: 'My Appointments',
      portalSubtitle: 'Technician Portal',
      roleLabel: 'Technician',
      destinations: destinations,
      selectedIndex: selectedIndex,
      userName: session?.fullName ?? 'Technician',
      onDestinationSelected: (index) {
        if (index == 0) {
          context.go('/technician/appointments');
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

class TechnicianAppointmentsShellPage extends StatelessWidget {
  const TechnicianAppointmentsShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TechnicianHomeShell(
      child: TechnicianAppointmentsScreen(),
    );
  }
}
