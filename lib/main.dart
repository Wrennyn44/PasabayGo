import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'admin/providers/admin_auth_provider.dart';
import 'admin/providers/admin_dashboard_provider.dart';
import 'admin/services/admin_auth_service.dart';
import 'admin/services/admin_data_service.dart';
import 'core/constants/app_strings.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/request_provider.dart';
import 'rider/providers/rider_auth_provider.dart';
import 'rider/providers/rider_earnings_provider.dart';
import 'rider/providers/rider_notification_provider.dart';
import 'rider/providers/rider_provider.dart';
import 'rider/providers/rider_schedule_provider.dart';
import 'rider/providers/rider_task_provider.dart';
import 'rider/services/earnings_service.dart';
import 'rider/services/rider_auth_service.dart';
import 'rider/services/rider_notification_service.dart';
import 'rider/services/rider_service.dart';
import 'rider/services/task_service.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/request_service.dart';
import 'services/storage_service.dart';
import 'supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseService.initialize();

  final apiClient = ApiClient();
  final storageService = StorageService();
  final authService = AuthService(
    apiClient: apiClient,
    storageService: storageService,
  );
  final requestService = RequestService(apiClient: apiClient);
  final notificationService = NotificationService(apiClient: apiClient);

  runApp(
    PasabayGoApp(
      authService: authService,
      storageService: storageService,
      requestService: requestService,
      notificationService: notificationService,
    ),
  );
}

class PasabayGoApp extends StatelessWidget {
  const PasabayGoApp({
    super.key,
    required this.authService,
    required this.storageService,
    required this.requestService,
    required this.notificationService,
  });

  final AuthService authService;
  final StorageService storageService;
  final RequestService requestService;
  final NotificationService notificationService;

  @override
  Widget build(BuildContext context) {
    final sharedApiClient = ApiClient();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authService: authService,
            storageService: storageService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(
            authService: authService,
            storageService: storageService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RequestProvider(requestService: requestService),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(
            notificationService: notificationService,
          ),
        ),
        // Rider providers for seamless Customer / Rider account registration
        ChangeNotifierProvider(
          create: (_) => RiderAuthProvider(
            authService: RiderAuthService(apiClient: sharedApiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderProvider(
            riderService: RiderService(apiClient: sharedApiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderTaskProvider(
            taskService: TaskService(apiClient: sharedApiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderScheduleProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderEarningsProvider(
            earningsService: EarningsService(apiClient: sharedApiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RiderNotificationProvider(
            notificationService: RiderNotificationService(
              apiClient: sharedApiClient,
            ),
          ),
        ),
        // Administrator providers for unified portal access
        ChangeNotifierProvider(
          create: (_) => AdminAuthProvider(
            authService: AdminAuthService(apiClient: sharedApiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminDashboardProvider(
            dataService: AdminDataService(apiClient: sharedApiClient),
          ),
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRouter.splash,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
