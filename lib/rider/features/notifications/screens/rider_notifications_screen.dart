import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/models/notification_model.dart';
import 'package:pasabaygo/rider/providers/rider_notification_provider.dart';
import 'package:pasabaygo/rider/routing/rider_router.dart';

/// RIDER SCREEN 14: Rider Notifications Screen
class RiderNotificationsScreen extends StatelessWidget {
  const RiderNotificationsScreen({super.key});

  IconData _iconFor(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.riderAssigned:
        return Icons.assignment_ind_outlined;
      case NotificationCategory.riderAccepted:
        return Icons.check_circle_outline_rounded;
      case NotificationCategory.rejected:
        return Icons.cancel_outlined;
      case NotificationCategory.scheduleChanged:
        return Icons.schedule_rounded;
      case NotificationCategory.paymentUpdate:
        return Icons.payments_outlined;
      case NotificationCategory.completed:
        return Icons.verified_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiderNotificationProvider>();
    final items = provider.notifications;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Rider Notifications'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: provider.markAllAsRead,
              child: const Text('Mark all read'),
            ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 720,
        child: items.isEmpty
            ? const Center(
                child: Text(
                  'No notifications yet.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return InkWell(
                    onTap: () {
                      provider.markAsRead(item.id);
                      if (item.requestId != null) {
                        Navigator.of(context).pushNamed(
                          RiderRouter.taskDetails,
                          arguments: item.requestId,
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: item.isRead
                            ? AppColors.background
                            : AppColors.lightPurpleTint.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: item.isRead
                              ? AppColors.border
                              : AppColors.primaryPurple.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.lightPurpleTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _iconFor(item.category),
                              color: AppColors.primaryPurple,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: item.isRead
                                              ? FontWeight.w600
                                              : FontWeight.w800,
                                          color: AppColors.primaryText,
                                        ),
                                      ),
                                    ),
                                    if (!item.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.accentOrange,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.message,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  DateFormat('MMM d, y • h:mm a')
                                      .format(item.createdAt),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
