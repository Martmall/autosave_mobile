import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/otp_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/booking/presentation/pages/booking_form_page.dart';
import '../../features/booking/presentation/pages/booking_status_page.dart';
import '../../features/booking/presentation/pages/bookings_list_page.dart';
import '../../features/car_detail/presentation/pages/car_detail_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/explore_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/review/presentation/pages/review_page.dart';
import '../../features/trip/presentation/pages/pickup_otp_page.dart';
import '../../features/trip/presentation/pages/active_trip_page.dart';
import '../../features/trip/presentation/pages/end_trip_page.dart';
import 'app_shell.dart';

/// Route name constants — keeps paths out of widget code.
class Routes {
  Routes._();
  static const splash = '/splash';
  static const login = '/login';
  static const otp = '/login/otp';
  static const home = '/home';
  static const explore = '/explore';
  static const bookings = '/bookings';
  static const profile = '/profile';
  static const carDetail = '/cars/:id';
  static const bookingForm = '/book/:carId';
  static const bookingStatus = '/bookings/:id';
  static const pickupOtp = '/bookings/:id/pickup';
  static const activeTrip = '/bookings/:id/trip';
  static const endTrip = '/bookings/:id/end-trip';
  static const review = '/bookings/:id/review';
}

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

/// Builds the GoRouter with redirects driven by AuthState.
///
/// Redirect logic:
///   - If auth is still unknown (bootstrapping), stay on /splash.
///   - If signed out and user tries anything other than /login or /splash → /login.
///   - If signed in and user is on /splash or /login → /home.
final routerProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    debugLogDiagnostics: false,
    refreshListenable: _RouterRefresher(ref),
    redirect: (context, state) {
      final path = state.matchedLocation;

      return authAsync.when(
        data: (auth) {
          final signedIn = auth is AuthSignedIn;
          final onAuthFlow = path == Routes.login ||
              path == Routes.otp ||
              path == Routes.splash;

          if (!signedIn && !onAuthFlow) return Routes.login;
          if (signedIn && onAuthFlow) return Routes.home;
          return null;
        },
        loading: () => Routes.splash,
        error: (_, __) => Routes.login,
      );
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: Routes.otp,
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return OtpPage(
            phone: extra?['phone'] as String? ?? '',
            maskedDestinations:
                (extra?['masked'] as Map?)?.cast<String, String>() ?? {},
          );
        },
      ),

      // Main shell: bottom nav between Home / Bookings / Profile.
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: Routes.home,
            builder: (_, __) => const HomePage(),
          ),
          GoRoute(
            path: Routes.explore,
            builder: (_, __) => const ExplorePage(),
          ),
          GoRoute(
            path: Routes.bookings,
            builder: (_, __) => const BookingsListPage(),
          ),
          GoRoute(
            path: Routes.profile,
            builder: (_, __) => const ProfilePage(),
          ),
        ],
      ),

      // Details + booking flow — pushed on top of the shell (no bottom nav).
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.carDetail,
        builder: (_, state) => CarDetailPage(
          carId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.bookingForm,
        builder: (_, state) => BookingFormPage(
          carId: int.parse(state.pathParameters['carId']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.bookingStatus,
        builder: (_, state) => BookingStatusPage(
          bookingId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.pickupOtp,
        builder: (_, state) => PickupOtpPage(
          bookingId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.activeTrip,
        builder: (_, state) => ActiveTripPage(
          bookingId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.endTrip,
        builder: (_, state) => EndTripPage(
          bookingId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.review,
        builder: (_, state) => ReviewPage(
          bookingId: int.parse(state.pathParameters['id']!),
        ),
      ),
    ],
  );
});

/// Forces GoRouter to re-evaluate redirects whenever auth state changes.
class _RouterRefresher extends ChangeNotifier {
  _RouterRefresher(Ref ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
  }
}
