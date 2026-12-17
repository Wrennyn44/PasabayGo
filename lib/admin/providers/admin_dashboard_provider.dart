import 'package:flutter/foundation.dart';
import 'package:pasabaygo/models/notification_model.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/models/review_model.dart';
import 'package:pasabaygo/rider/models/rider_profile_model.dart';
import 'package:pasabaygo/services/shared_mock_backend.dart';
import '../models/admin_models.dart';
import '../services/admin_data_service.dart';

/// Central Administrator state provider synchronized with [SharedMockBackend].
class AdminDashboardProvider extends ChangeNotifier {
  AdminDashboardProvider({required this._dataService});

  final AdminDataService _dataService;
  bool _isLoading = false;
  String? _lastError;

  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  List<CustomerRecordModel> get customers => _dataService.getCustomers();
  List<ManagedRiderModel> get riders => _dataService.getRiders();
  List<RequestModel> get requests => _dataService.getRequests();
  List<PaymentRecordModel> get payments => _dataService.getPayments();
  List<PricingServiceRuleModel> get pricingRules =>
      _dataService.getPricingRules();
  List<ReviewModel> get reviews => _dataService.getReviews();
  List<NotificationModel> get notifications => _dataService.getNotifications();
  List<ActivityLogModel> get activityLogs => _dataService.getActivityLogs();
  SystemSettingsModel get settings => _dataService.getSettings();

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  // KPI Metrics
  int get totalCustomers => customers.length;
  int get totalRiders => riders.length;
  int get pendingRequestsCount =>
      requests.where((r) => r.status == RequestStatus.pending).length;
  int get ongoingDeliveriesCount =>
      requests.where((r) => r.status.isOngoing).length;
  int get completedRequestsCount =>
      requests.where((r) => r.status == RequestStatus.completed).length;

  double get totalRevenue => payments
      .where((p) => p.status == AdminPaymentStatus.completed)
      .fold(0.0, (sum, p) => sum + p.amount);

  int get localDeliveryCount =>
      requests.where((r) => r.type == RequestType.localDelivery).length;
  int get errandServiceCount =>
      requests.where((r) => r.type == RequestType.errandService).length;
  int get pendingApprovalsCount => requests
      .where(
        (r) =>
            r.status == RequestStatus.pending ||
            r.status == RequestStatus.underReview,
      )
      .length;
  int get availableRidersCount => riders
      .where((r) => r.availability == RiderAvailability.available && r.isActive)
      .length;
  int get busyRidersCount => riders
      .where((r) => r.availability == RiderAvailability.busy && r.isActive)
      .length;
  int get offlineRidersCount => riders
      .where((r) => r.availability == RiderAvailability.offline || !r.isActive)
      .length;

  List<ManagedRiderModel> get eligibleRiders =>
      riders.where((r) => r.isEligibleForAssignment).toList();

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    await _dataService.syncAll();
    _isLoading = false;
    notifyListeners();
  }

  void toggleCustomerStatus(String customerId, String adminName) {
    _dataService.toggleCustomerStatus(customerId, adminName);
    notifyListeners();
  }

  void addRider({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String vehicleType,
    required String plateNumber,
    required String adminName,
  }) {
    _dataService.addRider(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      vehicleType: vehicleType,
      plateNumber: plateNumber,
      adminName: adminName,
    );
    notifyListeners();
  }

  void updateRiderApproval(
    String riderId,
    RiderApprovalStatus status,
    String adminName,
  ) {
    _dataService.updateRiderApproval(
      riderId: riderId,
      status: status,
      adminName: adminName,
    );
    notifyListeners();
  }

  void toggleRiderActive(String riderId, String adminName) {
    _dataService.toggleRiderActive(riderId, adminName);
    notifyListeners();
  }

  void approveRequest(String requestId, String adminName) {
    _dataService.approveRequest(requestId, adminName);
    notifyListeners();
  }

  bool rejectRequest(String requestId, String reason, String adminName) {
    _lastError = null;
    try {
      _dataService.rejectRequest(requestId, reason, adminName);
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  bool assignRider({
    required String requestId,
    required String riderId,
    required String adminName,
  }) {
    _lastError = null;
    try {
      _dataService.assignRider(
        requestId: requestId,
        riderId: riderId,
        adminName: adminName,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  void rescheduleRequest({
    required String requestId,
    required DateTime newDate,
    required String newTimeSlot,
    required String adminName,
  }) {
    _dataService.rescheduleRequest(
      requestId: requestId,
      newDate: newDate,
      newTimeSlot: newTimeSlot,
      adminName: adminName,
    );
    notifyListeners();
  }

  void updatePaymentStatus(
    String transactionId,
    AdminPaymentStatus status,
    String adminName,
  ) {
    _dataService.updatePaymentStatus(
      transactionId: transactionId,
      status: status,
      adminName: adminName,
    );
    notifyListeners();
  }

  void savePricingRule(PricingServiceRuleModel rule, String adminName) {
    _dataService.updatePricingRule(rule, adminName);
    notifyListeners();
  }

  void recordPayout(String riderId, double amount, String adminName) {
    _dataService.recordRiderPayout(
      riderId: riderId,
      amount: amount,
      adminName: adminName,
    );
    notifyListeners();
  }

  String? getReviewResponse(String reviewId) =>
      SharedMockBackend.instance.adminReviewResponses[reviewId];

  bool isReviewResolved(String reviewId) =>
      SharedMockBackend.instance.resolvedReviewIds.contains(reviewId);

  void respondToReview({
    required String reviewId,
    required String response,
    required bool markResolved,
    required String adminName,
  }) {
    _dataService.respondToReview(
      reviewId: reviewId,
      response: response,
      markResolved: markResolved,
      adminName: adminName,
    );
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final list = SharedMockBackend.instance.adminNotifications;
    final idx = list.indexWhere((n) => n.id == id);
    if (idx != -1 && !list[idx].isRead) {
      list[idx] = list[idx].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void sendAnnouncement({
    required String title,
    required String message,
    required String audience,
    required String adminName,
  }) {
    _dataService.sendAnnouncement(
      title: title,
      message: message,
      audience: audience,
      adminName: adminName,
    );
    notifyListeners();
  }

  void updateSettings(SystemSettingsModel updated, String adminName) {
    _dataService.updateSettings(updated, adminName);
    notifyListeners();
  }
}
