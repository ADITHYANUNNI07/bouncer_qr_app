import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bouncer_qr_app/data/models/event_model.dart';
import 'package:bouncer_qr_app/main.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/data/models/offline_booking_response.dart';
import 'package:bouncer_qr_app/presentation/screens/offline_booking_success_screen.dart';

class AppPages {
  static CustomTransitionPage buildPageWithDefaultTransition<T>({
    required BuildContext context,
    required GoRouterState state,
    required Widget child,
  }) => CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      const curve = Curves.easeInOut;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(position: animation.drive(tween), child: child);
    },
    transitionDuration: const Duration(milliseconds: 300),
  );

  static final router = GoRouter(
    initialLocation: RoutesPath.splashScreen,
    navigatorKey: kNavigatorKey,
    routes: [
      GoRoute(
        path: RoutesPath.splashScreen,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutesPath.loginScreen,
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        path: RoutesPath.scannerScreen,
        builder: (context, state) => const ScannerScreen(),
      ),
      GoRoute(
        path: RoutesPath.seatArrangementsScreen,
        builder: (context, state) => const SeatArrangementsScreen(),
      ),
      GoRoute(
        path: RoutesPath.offlineBookingFormScreen,
        builder: (context, state) => const OfflineBookingFormScreen(),
      ),
      GoRoute(
        path: RoutesPath.offlineBookingSuccessScreen,
        builder: (context, state) => OfflineBookingSuccessScreen(
          bookingResponse: state.extra as OfflineBookingResponse,
        ),
      ),
      GoRoute(
        path: RoutesPath.eventDetailScreen,
        builder: (context, state) =>
            EventDetailScreen(event: state.extra as EventModel),
      ),
      ShellRoute(
        builder: (context, state, child) => DashboardScreen(child: child),
        routes: [
          GoRoute(
            path: RoutesPath.dashboardScreen,
            builder: (context, state) => const HomeScreen(),
          ),

          GoRoute(
            path: RoutesPath.eventScreen,
            builder: (context, state) => const EventScreen(),
          ),
          GoRoute(
            path: RoutesPath.historyScreen,
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: RoutesPath.profileScreen,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}
