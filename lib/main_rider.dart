import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'rider/providers/rider_auth_provider.dart';
import 'rider/providers/rider_earnings_provider.dart';
import 'rider/providers/rider_notification_provider.dart';
import 'rider/providers/rider_provider.dart';
import 'rider/providers/rider_schedule_provider.dart';
import 'rider/providers/rider_task_provider.dart';
import 'rider/routing/rider_router.dart';
import 'rider/services/earnings_service.dart';
import 'rider/services/rider_auth_service.dart';
import 'rider/services/rider_notification_service.dart';
import 'rider/services/rider_service.dart';
import 'rider/services/task_service.dart';
import 'services/api_client.dart';
import 'supabase_service.dart';

/// Entrypoint for the PASABAYGO Rider Application:
/// `flutter run -t lib/main_rider.dart`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseService.initialize();

  final apiClient = ApiClient();
  runApp(
    PasabayGoRiderApp(
      riderAuthService: RiderAuthService(apiClient: apiClient),
      riderService: RiderService(apiClient: apiClient),
      taskService: TaskService(apiClient: apiClient),
      earningsService: EarningsService(apiClient: apiClient),
      notificationService: RiderNotificationService(apiClient: apiClient),
    ),
  );
}

class PasabayGoRiderApp extends StatelessWidget {
  const PasabayGoRiderApp({
    super.key,
    required this.riderAuthService,
    required this.riderService,
    required this.taskService,
    required this.earningsService,
    required this.notificationService,
  });

  final RiderAuthService riderAuthService;
  final RiderService riderService;
  final TaskService taskService;
  final EarningsService earningsService;
  final RiderNotificationService notificationService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => RiderAuthProvider(authService: riderAuthService),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderProvider(riderService: riderService),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderTaskProvider(taskService: taskService),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderScheduleProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderEarningsProvider(
            earningsService: earningsService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderNotificationProvider(
            notificationService: notificationService,
          ),
        ),
      ],
      child: MaterialApp(
        title: '${AppStrings.appName} Rider',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: RiderRouter.splash,
        onGenerateRoute: RiderRouter.onGenerateRoute,
      ),
    );
  }
}
