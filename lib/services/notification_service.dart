import '../core/constants/app_strings.dart';
import '../models/notification_model.dart';
import 'api_client.dart';

/// Provides customer notifications and future `/api/notifications/` integration.
class NotificationService {
  NotificationService({required this._apiClient});

  final ApiClient _apiClient;

  Future<List<NotificationModel>> fetchNotifications() async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.get(AppStrings.endpointNotifications);
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final now = DateTime.now();

    return [
      NotificationModel(
        id: 'NOTIF-01',
        title: 'Delivery Started',
        message:
            'Rider Marco Villanueva is now on the way to deliver request PBG-2026-1042.',
        category: NotificationCategory.started,
        createdAt: now.subtract(const Duration(minutes: 18)),
        isRead: false,
        requestId: 'PBG-2026-1042',
      ),
      NotificationModel(
        id: 'NOTIF-02',
        title: 'Rider Accepted Task',
        message:
            'Marco Villanueva accepted your Package Delivery request PBG-2026-1042.',
        category: NotificationCategory.riderAccepted,
        createdAt: now.subtract(const Duration(minutes: 45)),
        isRead: false,
        requestId: 'PBG-2026-1042',
      ),
      NotificationModel(
        id: 'NOTIF-03',
        title: 'Rider Assigned',
        message:
            'Carlo Mendoza has been assigned to your Medicine Pickup request PBG-2026-1041.',
        category: NotificationCategory.riderAssigned,
        createdAt: now.subtract(const Duration(hours: 3)),
        isRead: false,
        requestId: 'PBG-2026-1041',
      ),
      NotificationModel(
        id: 'NOTIF-04',
        title: 'Request Approved',
        message:
            'Your Medicine Pickup request PBG-2026-1041 has been approved by PASABAYGO Admin.',
        category: NotificationCategory.approved,
        createdAt: now.subtract(const Duration(hours: 4)),
        isRead: true,
        requestId: 'PBG-2026-1041',
      ),
      NotificationModel(
        id: 'NOTIF-05',
        title: 'Delivery Completed',
        message:
            'Your Grocery Shopping errand PBG-2026-1038 is complete. Tap to rate your rider!',
        category: NotificationCategory.completed,
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
        requestId: 'PBG-2026-1038',
      ),
      NotificationModel(
        id: 'NOTIF-06',
        title: 'Payment Update',
        message:
            'GCash payment of ₱105.00 for request PBG-2026-1042 has been verified.',
        category: NotificationCategory.paymentUpdate,
        createdAt: now.subtract(const Duration(hours: 1)),
        isRead: true,
        requestId: 'PBG-2026-1042',
      ),
    ];
  }
}
