import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/pasabaygo_logo.dart';
import 'package:pasabaygo/admin/features/activity_logs/screens/admin_activity_logs_screen.dart';
import 'package:pasabaygo/admin/features/approvals/screens/request_approval_screen.dart';
import 'package:pasabaygo/admin/features/assignments/screens/rider_assignment_screen.dart';
import 'package:pasabaygo/admin/features/customers/screens/customer_management_screen.dart';
import 'package:pasabaygo/admin/features/earnings/screens/rider_earnings_management_screen.dart';
import 'package:pasabaygo/admin/features/feedback/screens/feedback_management_screen.dart';
import 'package:pasabaygo/admin/features/monitoring/screens/delivery_monitoring_screen.dart';
import 'package:pasabaygo/admin/features/notifications/screens/admin_notifications_screen.dart';
import 'package:pasabaygo/admin/features/payments/screens/payment_management_screen.dart';
import 'package:pasabaygo/admin/features/pricing/screens/pricing_service_management_screen.dart';
import 'package:pasabaygo/admin/features/reports/screens/reports_analytics_screen.dart';
import 'package:pasabaygo/admin/features/requests/screens/service_request_management_screen.dart';
import 'package:pasabaygo/admin/features/riders/screens/rider_management_screen.dart';
import 'package:pasabaygo/admin/features/schedules/screens/schedule_management_screen.dart';
import 'package:pasabaygo/admin/features/settings/screens/admin_profile_settings_screen.dart';
import 'package:pasabaygo/admin/features/support/screens/admin_help_support_screen.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';
import 'package:pasabaygo/admin/routing/admin_router.dart';
import 'admin_dashboard_overview_screen.dart';

class _SidebarEntry {
  const _SidebarEntry({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// Desktop / Tablet Administrator Shell with collapsible 18-item sidebar and top bar.
class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({super.key, this.initialSection = 0});

  final int initialSection;

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  late int _selectedIndex;
  bool _sidebarCollapsed = false;

  static const List<_SidebarEntry> _items = [
    _SidebarEntry(label: 'Dashboard', icon: Icons.dashboard_outlined),
    _SidebarEntry(label: 'Customer Management', icon: Icons.people_outline),
    _SidebarEntry(label: 'Rider Management', icon: Icons.two_wheeler_rounded),
    _SidebarEntry(label: 'Service Requests', icon: Icons.assignment_outlined),
    _SidebarEntry(label: 'Request Approvals', icon: Icons.fact_check_outlined),
    _SidebarEntry(label: 'Rider Assignments', icon: Icons.person_add_outlined),
    _SidebarEntry(
      label: 'Delivery Monitoring',
      icon: Icons.local_shipping_outlined,
    ),
    _SidebarEntry(
      label: 'Schedule Management',
      icon: Icons.calendar_month_outlined,
    ),
    _SidebarEntry(label: 'Payment Management', icon: Icons.payments_outlined),
    _SidebarEntry(
      label: 'Pricing and Services',
      icon: Icons.sell_outlined,
    ),
    _SidebarEntry(
      label: 'Rider Earnings',
      icon: Icons.account_balance_wallet_outlined,
    ),
    _SidebarEntry(
      label: 'Reports and Analytics',
      icon: Icons.bar_chart_rounded,
    ),
    _SidebarEntry(
      label: 'Feedback and Complaints',
      icon: Icons.rate_review_outlined,
    ),
    _SidebarEntry(label: 'Notifications', icon: Icons.notifications_outlined),
    _SidebarEntry(label: 'Activity Logs', icon: Icons.history_rounded),
    _SidebarEntry(label: 'Settings', icon: Icons.settings_outlined),
    _SidebarEntry(label: 'Help and Support', icon: Icons.help_outline_rounded),
    _SidebarEntry(label: 'Logout', icon: Icons.logout_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialSection.clamp(0, 16);
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Log out of PASABAYGO Administration?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await context.read<AdminAuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AdminRouter.login,
      (route) => false,
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return AdminDashboardOverviewScreen(
          onNavigateToSection: (idx) => setState(() => _selectedIndex = idx),
        );
      case 1:
        return const CustomerManagementScreen();
      case 2:
        return const RiderManagementScreen();
      case 3:
        return const ServiceRequestManagementScreen();
      case 4:
        return const RequestApprovalScreen();
      case 5:
        return const RiderAssignmentScreen();
      case 6:
        return const DeliveryMonitoringScreen();
      case 7:
        return const ScheduleManagementScreen();
      case 8:
        return const PaymentManagementScreen();
      case 9:
        return const PricingServiceManagementScreen();
      case 10:
        return const RiderEarningsManagementScreen();
      case 11:
        return const ReportsAnalyticsScreen();
      case 12:
        return const FeedbackManagementScreen();
      case 13:
        return const AdminNotificationsScreen();
      case 14:
        return const AdminActivityLogsScreen();
      case 15:
        return AdminProfileSettingsScreen(onLogout: _logout);
      case 16:
        return const AdminHelpSupportScreen();
      default:
        return AdminDashboardOverviewScreen(
          onNavigateToSection: (idx) => setState(() => _selectedIndex = idx),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminAuthProvider>().currentAdmin;
    final unread = context.watch<AdminDashboardProvider>().unreadNotificationCount;

    if (admin == null) {
      return const Scaffold(
        body: Center(child: Text('Unauthorized: Please sign in as Admin.')),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        final sidebarWidth = _sidebarCollapsed ? 76.0 : 250.0;

        Widget buildSidebar({bool inDrawer = false}) {
          return Material(
            color: AppColors.background,
            child: SizedBox(
              width: inDrawer ? 260 : sidebarWidth,
              child: Column(
              children: [
                Container(
                  height: 68,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      const PasabayGoLogo(size: 36, showTitle: false),
                      if (!_sidebarCollapsed || inDrawer) ...[
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PASABAYGO',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryPurple,
                                ),
                              ),
                              Text(
                                'ADMINISTRATION',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accentOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      final isLogout = index == 17;
                      final selected = !isLogout && _selectedIndex == index;
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        child: ListTile(
                          dense: true,
                          selected: selected,
                          selectedTileColor: AppColors.primaryPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          leading: Icon(
                            item.icon,
                            size: 20,
                            color: isLogout
                                ? AppColors.error
                                : selected
                                    ? Colors.white
                                    : AppColors.secondaryText,
                          ),
                          title: (_sidebarCollapsed && !inDrawer)
                              ? null
                              : Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isLogout
                                        ? AppColors.error
                                        : selected
                                            ? Colors.white
                                            : AppColors.primaryText,
                                  ),
                                ),
                          onTap: () {
                            if (inDrawer) Navigator.pop(context);
                            if (isLogout) {
                              _logout();
                            } else {
                              setState(() => _selectedIndex = index);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.lightBackground,
          drawer: isDesktop ? null : Drawer(child: buildSidebar(inDrawer: true)),
          body: Row(
            children: [
              if (isDesktop)
                Container(
                  decoration: const BoxDecoration(
                    border: Border(right: BorderSide(color: AppColors.border)),
                  ),
                  child: buildSidebar(),
                ),
              Expanded(
                child: Column(
                  children: [
                    // Top Navigation Bar
                    Container(
                      height: 68,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (isDesktop)
                            IconButton(
                              tooltip: 'Toggle Sidebar',
                              icon: Icon(
                                _sidebarCollapsed
                                    ? Icons.menu_open_rounded
                                    : Icons.menu_rounded,
                              ),
                              onPressed: () => setState(
                                () => _sidebarCollapsed = !_sidebarCollapsed,
                              ),
                            )
                          else
                            Builder(
                              builder: (ctx) => IconButton(
                                icon: const Icon(Icons.menu_rounded),
                                onPressed: () => Scaffold.of(ctx).openDrawer(),
                              ),
                            ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'PASABAYGO Administration',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryText,
                              ),
                            ),
                          ),
                          if (isDesktop) ...[
                            SizedBox(
                              width: 240,
                              height: 38,
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Quick jump (Requests, Riders...)',
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    size: 18,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    borderSide: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                ),
                                onSubmitted: (q) {
                                  final lower = q.trim().toLowerCase();
                                  if (lower.contains('cust')) {
                                    setState(() => _selectedIndex = 1);
                                  } else if (lower.contains('rid')) {
                                    setState(() => _selectedIndex = 2);
                                  } else if (lower.contains('req')) {
                                    setState(() => _selectedIndex = 3);
                                  } else if (lower.contains('app')) {
                                    setState(() => _selectedIndex = 4);
                                  } else if (lower.contains('assign')) {
                                    setState(() => _selectedIndex = 5);
                                  } else if (lower.contains('pay')) {
                                    setState(() => _selectedIndex = 8);
                                  } else if (lower.contains('rep')) {
                                    setState(() => _selectedIndex = 11);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          IconButton(
                            tooltip: 'Notifications',
                            onPressed: () => setState(() => _selectedIndex = 13),
                            icon: Badge(
                              isLabelVisible: unread > 0,
                              label: Text('$unread'),
                              backgroundColor: AppColors.accentOrange,
                              child: const Icon(
                                Icons.notifications_none_rounded,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => setState(() => _selectedIndex = 15),
                            borderRadius: BorderRadius.circular(20),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 17,
                                  backgroundColor: AppColors.lightPurpleTint,
                                  child: Text(
                                    admin.fullName[0],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryPurple,
                                    ),
                                  ),
                                ),
                                if (isDesktop) ...[
                                  const SizedBox(width: 8),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        admin.fullName,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        admin.roleTitle,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.secondaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: _buildContent()),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
