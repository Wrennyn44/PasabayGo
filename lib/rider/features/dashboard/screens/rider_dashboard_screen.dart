import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/models/rider_profile_model.dart';
import 'package:pasabaygo/rider/providers/rider_auth_provider.dart';
import 'package:pasabaygo/rider/providers/rider_notification_provider.dart';
import 'package:pasabaygo/rider/providers/rider_provider.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/routing/rider_router.dart';
import 'package:pasabaygo/rider/widgets/rider_task_status_badge.dart';

/// RIDER SCREEN 03: Rider Dashboard / Home Screen
class RiderDashboardScreen extends StatelessWidget {
  const RiderDashboardScreen({
    super.key,
    required this.onOpenTasksTab,
    required this.onOpenNotificationsTab,
    required this.onOpenProfileTab,
  });

  final VoidCallback onOpenTasksTab;
  final VoidCallback onOpenNotificationsTab;
  final VoidCallback onOpenProfileTab;

  Future<void> _setAvailability(
    BuildContext context,
    RiderAvailability availability,
  ) async {
    final auth = context.read<RiderAuthProvider>();
    final rider = auth.currentRider;
    if (rider == null || rider.availability == availability) return;

    final updated = await context.read<RiderProvider>().updateAvailability(
          current: rider,
          availability: availability,
        );
    auth.setUpdatedRider(updated);
  }

  @override
  Widget build(BuildContext context) {
    final rider = context.watch<RiderAuthProvider>().currentRider;
    final taskProvider = context.watch<RiderTaskProvider>();
    final unreadCount = context.watch<RiderNotificationProvider>().unreadCount;

    final currentTask = taskProvider.currentAssignment;
    final availability = rider?.availability ?? RiderAvailability.available;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          maxWidth: 720,
          child: RefreshIndicator(
            onRefresh: () async {
              if (rider != null) {
                await taskProvider.loadTasks(rider.id);
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: PASABAYGO Logo, Rider Name, Notification Icon, Avatar
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.two_wheeler_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'PASABAY',
                                    style: TextStyle(
                                      color: AppColors.primaryPurple,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'GO',
                                    style: TextStyle(
                                      color: AppColors.accentOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              rider?.fullName ?? 'Rider Partner',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onOpenNotificationsTab,
                        icon: Badge(
                          isLabelVisible: unreadCount > 0,
                          label: Text('$unreadCount'),
                          backgroundColor: AppColors.error,
                          child: const Icon(
                            Icons.notifications_rounded,
                            color: AppColors.primaryPurple,
                            size: 26,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: onOpenProfileTab,
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.lightPurpleTint,
                          backgroundImage: !kIsWeb &&
                                  rider?.profileImagePath != null &&
                                  rider!.profileImagePath!.isNotEmpty
                              ? FileImage(File(rider.profileImagePath!))
                              : null,
                          child: (rider?.profileImagePath == null ||
                                  rider!.profileImagePath!.isEmpty ||
                                  kIsWeb)
                              ? Text(
                                  (rider?.firstName.isNotEmpty ?? false)
                                      ? rider!.firstName[0].toUpperCase()
                                      : 'R',
                                  style: const TextStyle(
                                    color: AppColors.primaryPurple,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Welcome Section
                  Text(
                    'Hello, ${rider?.fullName ?? 'Kerwin Noja'}!',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ready for your next delivery?',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Availability Status Switch Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Availability Status',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryText,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: availability.tintColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.circle,
                                    size: 8,
                                    color: availability.color,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    availability.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: availability.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: RiderAvailability.values.map((status) {
                            final selected = availability == status;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: status == RiderAvailability.offline
                                      ? 0
                                      : 8,
                                ),
                                child: InkWell(
                                  onTap: () => _setAvailability(context, status),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.primaryPurple
                                          : AppColors.lightBackground,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.primaryPurple
                                            : AppColors.border,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      status.label,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : AppColors.primaryText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Statistics Cards (2x2 Grid)
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.65,
                    children: [
                      _StatCard(
                        label: "Today's Assigned",
                        value: '${taskProvider.todayAssignedCount}',
                        icon: Icons.assignment_turned_in_outlined,
                        accent: AppColors.primaryPurple,
                      ),
                      _StatCard(
                        label: 'Pending Tasks',
                        value: '${taskProvider.pendingTasksCount}',
                        icon: Icons.pending_actions_rounded,
                        accent: AppColors.accentOrange,
                      ),
                      _StatCard(
                        label: 'Completed Tasks',
                        value: '${taskProvider.completedTasksCount}',
                        icon: Icons.check_circle_outline_rounded,
                        accent: AppColors.success,
                      ),
                      _StatCard(
                        label: "Today's Earnings",
                        value:
                            '${AppStrings.currencySymbol}${taskProvider.todayEarnings.toStringAsFixed(0)}',
                        icon: Icons.account_balance_wallet_outlined,
                        accent: AppColors.secondaryPurple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Quick Actions
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _QuickTile(
                        icon: Icons.assignment_rounded,
                        label: 'My Tasks',
                        onTap: onOpenTasksTab,
                      ),
                      const SizedBox(width: 10),
                      _QuickTile(
                        icon: Icons.calendar_month_rounded,
                        label: 'Schedule',
                        onTap: () => Navigator.of(context).pushNamed(
                          RiderRouter.schedule,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _QuickTile(
                        icon: Icons.payments_outlined,
                        label: 'Earnings',
                        onTap: () => Navigator.of(context).pushNamed(
                          RiderRouter.earnings,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _QuickTile(
                        icon: Icons.history_rounded,
                        label: 'History',
                        onTap: () => Navigator.of(context).pushNamed(
                          RiderRouter.history,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Current Assignment
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Current Assignment',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryText,
                        ),
                      ),
                      TextButton(
                        onPressed: onOpenTasksTab,
                        child: const Text('All Tasks'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (currentTask == null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 36,
                            color: AppColors.secondaryText,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No active assignments right now.',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                currentTask.requestId,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryPurple,
                                ),
                              ),
                              const Spacer(),
                              RiderTaskStatusBadge(status: currentTask.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${currentTask.serviceName} • ${currentTask.customerName}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _PinRow(
                            icon: Icons.my_location_rounded,
                            color: AppColors.primaryPurple,
                            text: currentTask.pickupAddress,
                          ),
                          const SizedBox(height: 4),
                          _PinRow(
                            icon: Icons.location_on_rounded,
                            color: AppColors.accentOrange,
                            text: currentTask.destinationAddress,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Scheduled: ${DateFormat('MMM d, y').format(currentTask.scheduledDate)} • ${currentTask.scheduledTimeSlot}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pushNamed(
                                  RiderRouter.taskDetails,
                                  arguments: currentTask.requestId,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentOrange,
                                minimumSize: const Size.fromHeight(44),
                              ),
                              child: const Text('View Details'),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ],
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primaryPurple, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinRow extends StatelessWidget {
  const _PinRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}
