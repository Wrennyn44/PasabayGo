import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/rider/providers/rider_notification_provider.dart';
import 'package:pasabaygo/rider/features/assigned_tasks/screens/assigned_tasks_screen.dart';
import 'package:pasabaygo/rider/features/notifications/screens/rider_notifications_screen.dart';
import 'package:pasabaygo/rider/features/profile/screens/rider_profile_screen.dart';
import 'rider_dashboard_screen.dart';

/// Bottom navigation shell for the Rider Application:
/// Home, My Tasks, Notifications, Profile.
class RiderShellScreen extends StatefulWidget {
  const RiderShellScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<RiderShellScreen> createState() => _RiderShellScreenState();
}

class _RiderShellScreenState extends State<RiderShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3);
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.watch<RiderNotificationProvider>().unreadCount;

    final screens = [
      RiderDashboardScreen(
        onOpenTasksTab: () => _switchTab(1),
        onOpenNotificationsTab: () => _switchTab(2),
        onOpenProfileTab: () => _switchTab(3),
      ),
      const AssignedTasksScreen(),
      const RiderNotificationsScreen(),
      const RiderProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _switchTab,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment_rounded),
              label: 'My Tasks',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: unreadCount > 0,
                label: Text('$unreadCount'),
                backgroundColor: AppColors.accentOrange,
                child: const Icon(Icons.notifications_outlined),
              ),
              activeIcon: Badge(
                isLabelVisible: unreadCount > 0,
                label: Text('$unreadCount'),
                backgroundColor: AppColors.accentOrange,
                child: const Icon(Icons.notifications_rounded),
              ),
              label: 'Notifications',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
