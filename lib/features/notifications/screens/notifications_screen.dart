import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/notification_model.dart';
import '../../../providers/notification_provider.dart';

/// SCREEN 14: Notifications Screen
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.submitted:
        return Icons.assignment_turned_in_outlined;
      case NotificationCategory.approved:
        return Icons.verified_outlined;
      case NotificationCategory.rejected:
        return Icons.cancel_outlined;
      case NotificationCategory.riderAssigned:
      case NotificationCategory.riderAccepted:
        return Icons.two_wheeler_rounded;
      case NotificationCategory.started:
        return Icons.local_shipping_outlined;
      case NotificationCategory.completed:
        return Icons.check_circle_outline_rounded;
      case NotificationCategory.scheduleChanged:
        return Icons.schedule_rounded;
      case NotificationCategory.paymentUpdate:
        return Icons.payments_outlined;
    }
  }

  Color _colorFor(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.completed:
      case NotificationCategory.approved:
        return AppColors.success;
      case NotificationCategory.rejected:
        return AppColors.error;
      case NotificationCategory.started:
      case NotificationCategory.paymentUpdate:
        return AppColors.accentOrange;
      default:
        return AppColors.primaryPurple;
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Notifications?'),
        content: const Text(
          'This will remove all notifications from your history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<NotificationProvider>().clearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final items = provider.notifications;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Notifications'),
        actions: [
          if (items.isNotEmpty) ...[
            TextButton(
              onPressed: provider.markAllAsRead,
              child: const Text('Mark all read'),
            ),
            IconButton(
              tooltip: 'Clear history',
              icon: const Icon(
                Icons.delete_sweep_outlined,
                color: AppColors.secondaryText,
              ),
              onPressed: () => _confirmClearAll(context),
            ),
          ],
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 720,
        child: items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: AppColors.lightPurpleTint,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_off_outlined,
                          size: 34,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'No Notifications Yet',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Updates about your deliveries, riders, and payments will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final accent = _colorFor(item.category);
                  return InkWell(
                    onTap: () {
                      provider.markAsRead(item.id);
                      if (item.requestId != null) {
                        Navigator.of(context).pushNamed(
                          AppRouter.trackRequest,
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
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _iconFor(item.category),
                              color: accent,
                              size: 22,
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
