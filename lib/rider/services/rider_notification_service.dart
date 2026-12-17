import '../../core/constants/app_strings.dart';
import '../../models/notification_model.dart';
import '../../services/api_client.dart';
import '../../services/shared_mock_backend.dart';

/// Fetches and updates Rider notifications from the shared backend.
class RiderNotificationService {
  RiderNotificationService({required this._apiClient});

  final ApiClient _apiClient;

  Future<List<NotificationModel>> fetchNotifications() async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.get(AppStrings.endpointNotifications);
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List<NotificationModel>.from(
      SharedMockBackend.instance.riderNotifications,
    );
  }
}
