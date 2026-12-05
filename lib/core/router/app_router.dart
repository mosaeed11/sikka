import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/logic/register_ui_state.dart';
import '../../features/auth/presentation/captain_verification_intro_screen.dart';
import '../../features/auth/presentation/choose_role_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/vehicle_documents_screen.dart';
import '../../features/rides/presentation/home_screen.dart';
import '../../features/rides/presentation/request_ride_screen.dart';
import '../../features/rides/presentation/matching_results_screen.dart';
import '../../features/rides/presentation/ride_details_screen.dart';
import '../../features/rides/presentation/create_ride_screen.dart';
import '../../features/captain/presentation/captain_home_screen.dart';
import '../../features/captain/presentation/ride_requests_screen.dart';
import '../../features/captain/presentation/captain_earnings_screen.dart';
import '../../features/bookings/presentation/booking_confirmation_screen.dart';
import '../../features/bookings/logic/request_state.dart';
import '../../features/rides/presentation/active_ride_screen.dart';
import '../../features/rides/data/ride_model.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/settings_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/wallet/presentation/wallet_screen.dart';
import '../../features/ratings/presentation/rate_screen.dart';
import '../../features/captain/presentation/vehicle_screen.dart';
import '../../features/captain/presentation/verification_screen.dart';
import '../../features/rides/presentation/my_rides_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String chooseRole = '/choose-role';
  static const String register = '/register';
  static const String vehicleDocuments = '/vehicle-documents';
  static const String captainIntro = '/captain-intro';
  static const String otp = '/otp';
  static const String forgotPassword = '/forgot-password';
  static const String passengerHome = '/passenger-home';
  static const String requestRide = '/request-ride';
  static const String matchingResults = '/matching-results';
  static const String rideDetails = '/ride-details';
  static const String bookingConfirmation = '/booking-confirmation';
  static const String captainHome = '/captain-home';
  static const String createRide = '/create-ride';
  static const String rideRequests = '/ride-requests';
  static const String captainEarnings = '/captain-earnings';
  static const String activeRide = '/active-ride';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String wallet = '/wallet';
  static const String rateRide = '/rate-ride';
  static const String captainVehicle = '/captain-vehicle';
  static const String captainVerification = '/captain-verification';
  static const String myRides = '/my-rides';
}

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.chooseRole,
        builder: (context, state) {
          final role = state.extra as SikkaUserRole? ?? SikkaUserRole.passenger;
          return ChooseRoleScreen(initialRole: role);
        },
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) {
          final role = state.extra as SikkaUserRole? ?? SikkaUserRole.passenger;
          return RegisterScreen(initialRole: role);
        },
      ),
      GoRoute(
        path: AppRoutes.vehicleDocuments,
        builder: (context, state) => const VehicleDocumentsScreen(),
      ),
      GoRoute(
        path: AppRoutes.captainIntro,
        builder: (context, state) => const CaptainVerificationIntroScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (context, state) {
          final phone = state.extra as String? ?? '01012345678';
          return OtpScreen(phoneNumber: phone);
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.passengerHome,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.requestRide,
        builder: (context, state) {
          final extraMap = state.extra as Map<String, dynamic>?;
          final pickup = extraMap?['pickup'] as String?;
          final dropoff = extraMap?['dropoff'] as String?;
          return RequestRideScreen(
            initialPickup: pickup,
            initialDropoff: dropoff,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.matchingResults,
        builder: (context, state) {
          final extraMap = state.extra as Map<String, dynamic>?;
          final pickup = extraMap?['pickup'] as String?;
          final dropoff = extraMap?['dropoff'] as String?;
          final seats = extraMap?['seats'] as int? ?? 1;
          return MatchingResultsScreen(
            initialPickup: pickup,
            initialDropoff: dropoff,
            seats: seats,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.rideDetails,
        builder: (context, state) {
          final extraMap = state.extra as Map<String, dynamic>?;
          return RideDetailsScreen(
            rideId: extraMap?['rideId'] as String?,
            captainName: (extraMap?['captainName'] ?? extraMap?['captain']) as String?,
            fare: extraMap?['fare'] as int?,
            seats: extraMap?['seats'] as int?,
            pickup: extraMap?['pickup'] as String?,
            dropoff: extraMap?['dropoff'] as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bookingConfirmation,
        builder: (context, state) {
          final requestState = state.extra as RequestState?;
          return BookingConfirmationScreen(initialRequest: requestState);
        },
      ),
      GoRoute(
        path: AppRoutes.captainHome,
        builder: (context, state) => const CaptainHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.createRide,
        builder: (context, state) => const CreateRideScreen(),
      ),
      GoRoute(
        path: AppRoutes.rideRequests,
        builder: (context, state) => const RideRequestsScreen(),
      ),
      GoRoute(
        path: AppRoutes.captainEarnings,
        builder: (context, state) => const CaptainEarningsScreen(),
      ),
      GoRoute(
        path: AppRoutes.activeRide,
        builder: (context, state) {
          final ride = state.extra as RideModel?;
          return ActiveRideScreen(initialRide: ride);
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: AppRoutes.rateRide,
        builder: (context, state) {
          final ride = state.extra as RideModel?;
          return RateScreen(ride: ride);
        },
      ),
      GoRoute(
        path: AppRoutes.captainVehicle,
        builder: (context, state) => const VehicleScreen(),
      ),
      GoRoute(
        path: AppRoutes.captainVerification,
        builder: (context, state) => const VerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.myRides,
        builder: (context, state) {
          final isCaptain = state.extra is bool ? state.extra as bool : null;
          return MyRidesScreen(isCaptain: isCaptain);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('المسار غير متوفر: ${state.uri}'),
      ),
    ),
  );
}
