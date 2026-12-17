import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/core/widgets/pasabaygo_logo.dart';
import 'package:pasabaygo/rider/providers/rider_auth_provider.dart';
import 'package:pasabaygo/rider/providers/rider_earnings_provider.dart';
import 'package:pasabaygo/rider/providers/rider_notification_provider.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/routing/rider_router.dart';

/// RIDER SCREEN 01: Rider Splash Screen
class RiderSplashScreen extends StatefulWidget {
  const RiderSplashScreen({super.key});

  @override
  State<RiderSplashScreen> createState() => _RiderSplashScreenState();
}

class _RiderSplashScreenState extends State<RiderSplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final auth = context.read<RiderAuthProvider>();
    final taskProvider = context.read<RiderTaskProvider>();
    final notificationProvider = context.read<RiderNotificationProvider>();
    final earningsProvider = context.read<RiderEarningsProvider>();

    final results = await Future.wait<dynamic>([
      auth.initializeSession(),
      notificationProvider.loadNotifications(),
      Future<void>.delayed(const Duration(milliseconds: 1200)),
    ]);

    if (!mounted) return;
    final isAuthenticated = results[0] as bool;
    if (isAuthenticated && auth.currentRider != null) {
      await taskProvider.loadTasks(auth.currentRider!.id);
      await earningsProvider.loadEarnings(taskProvider.tasks);
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      isAuthenticated ? RiderRouter.dashboard : RiderRouter.login,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryPurple,
              AppColors.secondaryPurple,
              Colors.white,
            ],
            stops: [0.0, 0.52, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              const PasabayGoLogo(
                size: 88,
                lightMode: true,
                showTitle: false,
              ),
              const SizedBox(height: 14),
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Colors.white,
                  ),
                  children: [
                    TextSpan(text: 'PASABAY'),
                    TextSpan(
                      text: 'GO',
                      style: TextStyle(color: AppColors.accentOrange),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentOrange,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'RIDER PARTNER',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  AppStrings.riderTagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
              ),
              const Spacer(flex: 2),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.8,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryPurple,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Verifying rider credentials...',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.secondaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
