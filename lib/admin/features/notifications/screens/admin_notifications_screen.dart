import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 15: Notifications Management
class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key});

  void _showAnnouncementDialog(
    BuildContext context,
    AdminDashboardProvider dash,
    String adminName,
  ) {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    var audience = 'All';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Send System Announcement'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: audience,
                  decoration: const InputDecoration(labelText: 'Audience'),
                  items: ['All', 'Customers', 'Riders']
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setStateDialog(() => audience = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: msgCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Message'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty ||
                    msgCtrl.text.trim().isEmpty) {
                  return;
                }
                dash.sendAnnouncement(
                  title: titleCtrl.text,
                  message: msgCtrl.text,
                  audience: audience,
                  adminName: adminName,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Send Announcement'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final adminName =
        context.watch<AdminAuthProvider>().currentAdmin?.fullName ?? 'Admin';
    final items = dash.notifications;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Notifications & Announcements',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () =>
                    _showAnnouncementDialog(context, dash, adminName),
                icon: const Icon(Icons.campaign_outlined, size: 18),
                label: const Text('Send Announcement'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  minimumSize: const Size(175, 42),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...items.map(
            (n) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: n.isRead
                    ? AppColors.background
                    : AppColors.lightPurpleTint.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.primaryPurple,
                ),
                title: Text(
                  n.title,
                  style: TextStyle(
                    fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  '${n.message}\n${DateFormat('MMM d, h:mm a').format(n.createdAt)}',
                ),
                trailing: n.isRead
                    ? null
                    : TextButton(
                        onPressed: () => dash.markNotificationRead(n.id),
                        child: const Text('Mark Read'),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
