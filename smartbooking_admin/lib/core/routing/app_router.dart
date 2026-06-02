import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../shared/widgets/admin_home_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _AuthRouterRefresh(ref),
    redirect: (context, state) {
      final status = authState.status;
      final loggingIn = state.matchedLocation == '/login';

      if (status == AuthStatus.unknown) {
        return null;
      }

      if (status != AuthStatus.authenticated) {
        return loggingIn ? null : '/login';
      }

      if (loggingIn) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardShellPage(),
      ),
      GoRoute(
        path: '/appointments',
        builder: (context, state) => const AppointmentsShellPage(),
      ),
      GoRoute(
        path: '/services',
        builder: (context, state) => const ServicesShellPage(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsShellPage(),
      ),
      GoRoute(
        path: '/reference-data',
        builder: (context, state) => const ReferenceDataShellPage(),
      ),
    ],
  );
});

class _AuthRouterRefresh extends ChangeNotifier {
  _AuthRouterRefresh(this.ref) {
    ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }

  final Ref ref;
}
