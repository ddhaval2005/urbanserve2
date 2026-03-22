import 'package:flutter/material.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/auth/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/role_selection_screen.dart';
import '../../features/user/user_main_screen.dart';
import '../../features/user/search_results_screen.dart';
import '../../features/user/category_providers_screen.dart';
import '../../features/user/provider_detail_screen.dart';
import '../../features/user/booking_screen.dart';
import '../../features/user/booking_confirmation_screen.dart';
import '../../features/user/booking_detail_screen.dart';
import '../../features/user/review_screen.dart';
import '../../features/provider/provider_setup_screen.dart';
import '../../features/provider/provider_main_screen.dart';
import '../../features/provider/provider_booking_detail_screen.dart';

import '../../features/shared/edit_profile_screen.dart';
import '../../features/shared/notifications_screen.dart';
import '../../features/shared/settings_screen.dart';
import '../../features/shared/help_support_screen.dart';
import '../../features/shared/address_picker_screen.dart';
import 'package:latlong2/latlong2.dart';

class AppRouter {
  AppRouter._();

  // Route names
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String roleSelection = '/role-selection';
  static const String userMain = '/user-main';
  static const String searchResults = '/search-results';
  static const String categoryProviders = '/category-providers';
  static const String providerDetail = '/provider-detail';
  static const String booking = '/booking';
  static const String bookingConfirmation = '/booking-confirmation';
  static const String bookingDetail = '/booking-detail';
  static const String review = '/review';
  static const String providerSetup = '/provider-setup';
  static const String providerMain = '/provider-main';
  static const String providerBookingDetail = '/provider-booking-detail';
  static const String editProviderProfile = '/edit-provider-profile';
  static const String editProfile = '/edit-profile';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String helpSupport = '/help-support';
  static const String addressPicker = '/address-picker';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), routeSettings);
      case onboarding:
        return _buildRoute(const OnboardingScreen(), routeSettings);
      case login:
        return _buildRoute(const LoginScreen(), routeSettings);
      case register:
        return _buildRoute(const RegisterScreen(), routeSettings);
      case forgotPassword:
        return _buildRoute(const ForgotPasswordScreen(), routeSettings);
      case roleSelection:
        return _buildRoute(const RoleSelectionScreen(), routeSettings);
      case userMain:
        return _buildRoute(const UserMainScreen(), routeSettings);
      case searchResults:
        final query = routeSettings.arguments as String? ?? '';
        return _buildRoute(SearchResultsScreen(query: query), routeSettings);
      case categoryProviders:
        final category = routeSettings.arguments as String? ?? '';
        return _buildRoute(
            CategoryProvidersScreen(category: category), routeSettings);
      case providerDetail:
        final providerId = routeSettings.arguments as String? ?? '';
        return _buildRoute(
            ProviderDetailScreen(providerId: providerId), routeSettings);
      case booking:
        final providerId = routeSettings.arguments as String? ?? '';
        return _buildRoute(
            BookingScreen(providerId: providerId), routeSettings);
      case bookingConfirmation:
        final bookingId = routeSettings.arguments as String? ?? '';
        return _buildRoute(
            BookingConfirmationScreen(bookingId: bookingId), routeSettings);
      case bookingDetail:
        final bookingId = routeSettings.arguments as String? ?? '';
        return _buildRoute(
            BookingDetailScreen(bookingId: bookingId), routeSettings);
      case review:
        final args = routeSettings.arguments as Map<String, String>? ?? {};
        return _buildRoute(
            ReviewScreen(
                bookingId: args['bookingId'] ?? '',
                providerId: args['providerId'] ?? ''),
            routeSettings);
      case providerSetup:
        return _buildRoute(const ProviderSetupScreen(), routeSettings);
      case providerMain:
        return _buildRoute(const ProviderMainScreen(), routeSettings);
      case providerBookingDetail:
        final bookingId = routeSettings.arguments as String? ?? '';
        return _buildRoute(
            ProviderBookingDetailScreen(bookingId: bookingId), routeSettings);
      case editProviderProfile:
        return _buildRoute(const EditProfileScreen(), routeSettings);
      case editProfile:
        return _buildRoute(const EditProfileScreen(), routeSettings);
      case notifications:
        return _buildRoute(const NotificationsScreen(), routeSettings);
      case settings:
        return _buildRoute(const SettingsScreen(), routeSettings);
      case helpSupport:
        return _buildRoute(const HelpSupportScreen(), routeSettings);
      case addressPicker:
        final initialPos = routeSettings.arguments as LatLng?;
        return _buildRoute(AddressPickerScreen(initialLocation: initialPos), routeSettings);
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Route not found: ${routeSettings.name}')),
          ),
        );
    }
  }

  static MaterialPageRoute _buildRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => page,
      settings: settings,
    );
  }
}
