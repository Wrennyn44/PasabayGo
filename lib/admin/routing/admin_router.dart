import 'package:flutter/material.dart';
import 'package:pasabaygo/admin/features/authentication/screens/admin_login_screen.dart';
import 'package:pasabaygo/admin/features/dashboard/screens/admin_shell_screen.dart';

/// Named route generator for the PASABAYGO Administrator Dashboard.
class AdminRouter {
  AdminRouter._();

  static const String login = '/admin/login';
  static const String shell = '/admin/dashboard';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case shell:
        final initialSection =
            settings.arguments is int ? settings.arguments as int : 0;
        return MaterialPageRoute<dynamic>(
          builder: (_) => AdminShellScreen(initialSection: initialSection),
          settings: settings,
        );
      case login:
      default:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const AdminLoginScreen(),
          settings: settings,
        );
    }
  }
}
