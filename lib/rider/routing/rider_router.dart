import 'package:flutter/material.dart';

import '../features/assigned_tasks/screens/assigned_tasks_screen.dart';
import '../features/authentication/screens/rider_login_screen.dart';
import '../features/customer_contact/screens/customer_contact_screen.dart';
import '../features/dashboard/screens/rider_shell_screen.dart';
import '../features/earnings/screens/earnings_screen.dart';
import '../features/history/screens/task_history_screen.dart';
import '../features/notifications/screens/rider_notifications_screen.dart';
import '../features/profile/screens/edit_rider_profile_screen.dart';
import '../features/profile/screens/rider_change_password_screen.dart';
import '../features/profile/screens/rider_profile_screen.dart';
import '../features/schedule/screens/rider_schedule_screen.dart';
import '../features/splash/screens/rider_splash_screen.dart';
import '../features/support/screens/rider_help_support_screen.dart';
import '../features/task_details/screens/task_acceptance_screen.dart';
import '../features/task_details/screens/task_details_screen.dart';
import '../features/task_execution/screens/delivery_completion_screen.dart';
import '../features/task_execution/screens/task_execution_screen.dart';
import '../features/tracking/screens/map_route_screen.dart';
import '../features/vehicle/screens/vehicle_info_screen.dart';

/// Centralized named routes for the PASABAYGO Rider Application.
class RiderRouter {
  RiderRouter._();

  static const String splash = '/';
  static const String login = '/rider/login';
  static const String dashboard = '/rider/dashboard';
  static const String assignedTasks = '/rider/tasks';
  static const String taskDetails = '/rider/task-details';
  static const String taskAcceptance = '/rider/task-accepted';
  static const String taskExecution = '/rider/task-execution';
  static const String mapRoute = '/rider/map-route';
  static const String customerContact = '/rider/customer-contact';
  static const String deliveryCompletion = '/rider/task-completed';
  static const String schedule = '/rider/schedule';
  static const String earnings = '/rider/earnings';
  static const String history = '/rider/history';
  static const String notifications = '/rider/notifications';
  static const String profile = '/rider/profile';
  static const String editProfile = '/rider/edit-profile';
  static const String changePassword = '/rider/change-password';
  static const String vehicleInfo = '/rider/vehicle-info';
  static const String helpSupport = '/rider/help-support';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildRoute(const RiderSplashScreen(), settings);
      case login:
        return _buildRoute(const RiderLoginScreen(), settings);
      case dashboard:
        final initialIndex =
            settings.arguments is int ? settings.arguments as int : 0;
        return _buildRoute(
          RiderShellScreen(initialIndex: initialIndex),
          settings,
        );
      case assignedTasks:
        return _buildRoute(const AssignedTasksScreen(), settings);
      case taskDetails:
        final requestId = settings.arguments as String;
        return _buildRoute(
          TaskDetailsScreen(requestId: requestId),
          settings,
        );
      case taskAcceptance:
        final requestId = settings.arguments as String;
        return _buildRoute(
          TaskAcceptanceScreen(requestId: requestId),
          settings,
        );
      case taskExecution:
        final requestId = settings.arguments as String;
        return _buildRoute(
          TaskExecutionScreen(requestId: requestId),
          settings,
        );
      case mapRoute:
        final requestId = settings.arguments as String;
        return _buildRoute(
          MapRouteScreen(requestId: requestId),
          settings,
        );
      case customerContact:
        final requestId = settings.arguments as String;
        return _buildRoute(
          CustomerContactScreen(requestId: requestId),
          settings,
        );
      case deliveryCompletion:
        final requestId = settings.arguments as String;
        return _buildRoute(
          DeliveryCompletionScreen(requestId: requestId),
          settings,
        );
      case schedule:
        return _buildRoute(const RiderScheduleScreen(), settings);
      case earnings:
        return _buildRoute(const EarningsScreen(), settings);
      case history:
        return _buildRoute(const TaskHistoryScreen(), settings);
      case notifications:
        return _buildRoute(const RiderNotificationsScreen(), settings);
      case profile:
        return _buildRoute(const RiderProfileScreen(), settings);
      case editProfile:
        return _buildRoute(const EditRiderProfileScreen(), settings);
      case changePassword:
        return _buildRoute(const RiderChangePasswordScreen(), settings);
      case vehicleInfo:
        return _buildRoute(const VehicleInfoScreen(), settings);
      case helpSupport:
        return _buildRoute(const RiderHelpSupportScreen(), settings);
      default:
        return _buildRoute(const RiderSplashScreen(), settings);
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
