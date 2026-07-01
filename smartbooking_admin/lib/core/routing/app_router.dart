import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';



import '../../features/auth/login_screen.dart';

import '../../features/auth/providers/auth_provider.dart';

import '../../shared/widgets/admin_home_shell.dart';

import '../../shared/widgets/technician_home_shell.dart';



const _adminRoutes = [

  '/dashboard',

  '/appointments',

  '/services',

  '/reports',

  '/reference-data',

  '/users',

  '/reviews',

  '/notifications',

];



final routerProvider = Provider<GoRouter>((ref) {

  final authState = ref.watch(authProvider);



  return GoRouter(

    initialLocation: '/login',

    refreshListenable: _AuthRouterRefresh(ref),

    redirect: (context, state) {

      final status = authState.status;

      final session = authState.session;

      final loggingIn = state.matchedLocation == '/login';

      final location = state.matchedLocation;



      if (status == AuthStatus.unknown) {

        return null;

      }



      if (status != AuthStatus.authenticated) {

        return loggingIn ? null : '/login';

      }



      final homeRoute = session?.homeRoute ?? '/login';



      if (loggingIn) {

        return homeRoute;

      }



      final isTechnicianOnly =

          session?.isTechnician == true && session?.isAdmin != true;



      if (isTechnicianOnly) {

        if (_adminRoutes.contains(location)) {

          return '/technician/appointments';

        }

        return null;

      }



      if (location.startsWith('/technician')) {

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

      GoRoute(

        path: '/users',

        builder: (context, state) => const UsersShellPage(),

      ),

      GoRoute(

        path: '/reviews',

        builder: (context, state) => const ReviewsShellPage(),

      ),

      GoRoute(

        path: '/notifications',

        builder: (context, state) => const NotificationsShellPage(),

      ),

      GoRoute(

        path: '/technician/appointments',

        builder: (context, state) => const TechnicianAppointmentsShellPage(),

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


