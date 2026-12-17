import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'admin/providers/admin_auth_provider.dart';
import 'admin/providers/admin_dashboard_provider.dart';
import 'admin/routing/admin_router.dart';
import 'admin/services/admin_auth_service.dart';
import 'admin/services/admin_data_service.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'services/api_client.dart';
import 'supabase_service.dart';

/// Entrypoint for the PASABAYGO Administrator Dashboard:
/// `flutter run -t lib/main_admin.dart -d windows` (or `-d chrome`)
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseService.initialize();

  final apiClient = ApiClient();

  runApp(
    PasabayGoAdminApp(
      adminAuthService: AdminAuthService(apiClient: apiClient),
      adminDataService: AdminDataService(apiClient: apiClient),
    ),
  );
}

class PasabayGoAdminApp extends StatelessWidget {
  const PasabayGoAdminApp({
    super.key,
    required this.adminAuthService,
    required this.adminDataService,
  });

  final AdminAuthService adminAuthService;
  final AdminDataService adminDataService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AdminAuthProvider(authService: adminAuthService),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminDashboardProvider(dataService: adminDataService),
        ),
      ],
      child: MaterialApp(
        title: '${AppStrings.appName} Administration',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AdminRouter.login,
        onGenerateRoute: AdminRouter.onGenerateRoute,
      ),
    );
  }
}
