import 'package:flutter/material.dart';

import '../../features/addresses/screens/saved_addresses_screen.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/authentication/screens/registration_screen.dart';
import '../../features/checkout/screens/request_success_screen.dart';
import '../../features/checkout/screens/request_summary_screen.dart';
import '../../features/delivery/screens/local_delivery_request_screen.dart';
import '../../features/errand/screens/errand_request_screen.dart';
import '../../features/home/screens/main_shell_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/profile/screens/change_password_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/payment_methods_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/requests/screens/my_requests_screen.dart';
import '../../features/reviews/screens/my_reviews_screen.dart';
import '../../features/reviews/screens/rate_review_screen.dart';
import '../../features/rider/screens/rider_info_screen.dart';
import '../../features/scheduling/screens/schedule_screen.dart';
import '../../features/services/screens/service_selection_screen.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../../features/support/screens/help_support_screen.dart';
import '../../features/tracking/screens/track_request_screen.dart';
import '../../models/service_model.dart';
import '../../admin/routing/admin_router.dart';
import '../../rider/routing/rider_router.dart';

/// Centralized named routes and route generation for PASABAYGO.
class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String mainShell = '/home';
  static const String serviceSelection = '/services';
  static const String deliveryRequest = '/delivery-request';
  static const String errandRequest = '/errand-request';
  static const String schedule = '/schedule';
  static const String requestSummary = '/request-summary';
  static const String requestSuccess = '/request-success';
  static const String trackRequest = '/track-request';
  static const String riderInfo = '/rider-info';
  static const String myRequests = '/my-requests';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';
  static const String paymentMethods = '/payment-methods';
  static const String savedAddresses = '/saved-addresses';
  static const String rateReview = '/rate-review';
  static const String myReviews = '/my-reviews';
  static const String helpSupport = '/help-support';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    if (settings.name != null && settings.name!.startsWith('/rider/')) {
      return RiderRouter.onGenerateRoute(settings);
    }
    if (settings.name != null && settings.name!.startsWith('/admin/')) {
      return AdminRouter.onGenerateRoute(settings);
    }

    switch (settings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), settings);
      case login:
        return _buildRoute(const LoginScreen(), settings);
      case register:
        return _buildRoute(const RegistrationScreen(), settings);
      case mainShell:
        final initialIndex = settings.arguments is int
            ? settings.arguments as int
            : 0;
        return _buildRoute(
          MainShellScreen(initialIndex: initialIndex),
          settings,
        );
      case serviceSelection:
        final initialCategory = settings.arguments is ServiceCategory
            ? settings.arguments as ServiceCategory
            : null;
        return _buildRoute(
          ServiceSelectionScreen(initialCategory: initialCategory),
          settings,
        );
      case deliveryRequest:
        final initialService = settings.arguments is String
            ? settings.arguments as String
            : null;
        return _buildRoute(
          LocalDeliveryRequestScreen(initialServiceName: initialService),
          settings,
        );
      case errandRequest:
        final initialCategory = settings.arguments is String
            ? settings.arguments as String
            : null;
        return _buildRoute(
          ErrandRequestScreen(initialCategory: initialCategory),
          settings,
        );
      case schedule:
        return _buildRoute(const ScheduleScreen(), settings);
      case requestSummary:
        return _buildRoute(const RequestSummaryScreen(), settings);
      case requestSuccess:
        final requestId = settings.arguments as String;
        return _buildRoute(
          RequestSuccessScreen(requestId: requestId),
          settings,
        );
      case trackRequest:
        final requestId = settings.arguments as String;
        return _buildRoute(
          TrackRequestScreen(requestId: requestId),
          settings,
        );
      case riderInfo:
        final args = settings.arguments as Map<String, dynamic>;
        return _buildRoute(
          RiderInfoScreen(
            riderId: args['riderId'] as String,
            assignedTask: args['assignedTask'] as String,
          ),
          settings,
        );
      case myRequests:
        return _buildRoute(const MyRequestsScreen(), settings);
      case notifications:
        return _buildRoute(const NotificationsScreen(), settings);
      case profile:
        return _buildRoute(const ProfileScreen(), settings);
      case editProfile:
        return _buildRoute(const EditProfileScreen(), settings);
      case changePassword:
        return _buildRoute(const ChangePasswordScreen(), settings);
      case paymentMethods:
        return _buildRoute(const PaymentMethodsScreen(), settings);
      case savedAddresses:
        final selectMode = settings.arguments is bool
            ? settings.arguments as bool
            : false;
        return _buildRoute(
          SavedAddressesScreen(selectMode: selectMode),
          settings,
        );
      case rateReview:
        final requestId = settings.arguments as String;
        return _buildRoute(
          RateReviewScreen(requestId: requestId),
          settings,
        );
      case myReviews:
        return _buildRoute(const MyReviewsScreen(), settings);
      case helpSupport:
        return _buildRoute(const HelpSupportScreen(), settings);
      default:
        return _buildRoute(const SplashScreen(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _buildRoute(
    Widget child,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => child,
      settings: settings,
    );
  }
}
