import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/models/notification_model.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/models/review_model.dart';
import 'package:pasabaygo/models/rider_model.dart';
import 'package:pasabaygo/rider/models/rider_profile_model.dart';
import 'package:pasabaygo/services/api_client.dart';
import 'package:pasabaygo/services/shared_mock_backend.dart';
import '../models/admin_models.dart';

/// Connects the Administrator Dashboard to the shared Django REST Framework
/// contract and [SharedMockBackend] during local/mock execution.
class AdminDataService {
  AdminDataService({required this._apiClient});

  final ApiClient _apiClient;

  SharedMockBackend get _db => SharedMockBackend.instance;

  Future<void> syncAll() async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.get(AppStrings.endpointAdminDashboard);
    }
    await Future<void>.delayed(const Duration(milliseconds: 120));
  }

  List<CustomerRecordModel> getCustomers() => List.unmodifiable(_db.customers);
  List<ManagedRiderModel> getRiders() => List.unmodifiable(_db.managedRiders);
  List<RequestModel> getRequests() => List.unmodifiable(_db.requests);
  List<PaymentRecordModel> getPayments() => List.unmodifiable(_db.payments);
  List<PricingServiceRuleModel> getPricingRules() =>
      List.unmodifiable(_db.pricingRules);
  List<ReviewModel> getReviews() => List.unmodifiable(_db.reviews);
  List<NotificationModel> getNotifications() =>
      List.unmodifiable(_db.adminNotifications);
  List<ActivityLogModel> getActivityLogs() =>
      List.unmodifiable(_db.activityLogs);
  SystemSettingsModel getSettings() => _db.systemSettings;

  void toggleCustomerStatus(String customerId, String adminName) {
    final idx = _db.customers.indexWhere((c) => c.id == customerId);
    if (idx == -1) return;
    final c = _db.customers[idx];
    _db.customers[idx] = c.copyWith(isActive: !c.isActive);
    _db.recordActivity(
      adminName: adminName,
      action: c.isActive ? 'Deactivated Customer' : 'Activated Customer',
      targetRef: c.id,
      previousValue: c.isActive ? 'Active' : 'Inactive',
      updatedValue: !c.isActive ? 'Active' : 'Inactive',
    );
  }

  void addRider({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String vehicleType,
    required String plateNumber,
    required String adminName,
  }) {
    final newId = 'RDR-${10 + _db.managedRiders.length + 1}';
    _db.managedRiders.add(
      ManagedRiderModel(
        id: newId,
        fullName: fullName.trim(),
        email: email.trim(),
        phoneNumber: phoneNumber.trim(),
        vehicleType: vehicleType.trim(),
        plateNumber: plateNumber.trim(),
        availability: RiderAvailability.available,
        approvalStatus: RiderApprovalStatus.approved,
        isActive: true,
        rating: 5.0,
        completedDeliveries: 0,
        paidEarnings: 0,
      ),
    );
    _db.riders[newId] = RiderModel(
      id: newId,
      name: fullName.trim(),
      contactNumber: phoneNumber.trim(),
      vehicleType: vehicleType.trim(),
      plateNumber: plateNumber.trim(),
      rating: 5.0,
      completedTasks: 0,
    );
    _db.recordActivity(
      adminName: adminName,
      action: 'Added Rider Account',
      targetRef: newId,
      updatedValue: fullName.trim(),
    );
  }

  void updateRiderApproval({
    required String riderId,
    required RiderApprovalStatus status,
    required String adminName,
  }) {
    final idx = _db.managedRiders.indexWhere((r) => r.id == riderId);
    if (idx == -1) return;
    final r = _db.managedRiders[idx];
    final prev = r.approvalStatus.label;
    _db.managedRiders[idx] = r.copyWith(
      approvalStatus: status,
      availability: status == RiderApprovalStatus.approved
          ? RiderAvailability.available
          : RiderAvailability.offline,
    );
    if (status == RiderApprovalStatus.approved) {
      _db.riders[r.id] = RiderModel(
        id: r.id,
        name: r.fullName,
        contactNumber: r.phoneNumber,
        vehicleType: r.vehicleType,
        plateNumber: r.plateNumber,
        rating: r.rating,
        completedTasks: r.completedDeliveries,
      );
    }
    _db.recordActivity(
      adminName: adminName,
      action: 'Updated Rider Approval',
      targetRef: r.id,
      previousValue: prev,
      updatedValue: status.label,
    );
  }

  void toggleRiderActive(String riderId, String adminName) {
    final idx = _db.managedRiders.indexWhere((r) => r.id == riderId);
    if (idx == -1) return;
    final r = _db.managedRiders[idx];
    _db.managedRiders[idx] = r.copyWith(isActive: !r.isActive);
    _db.recordActivity(
      adminName: adminName,
      action: r.isActive ? 'Deactivated Rider' : 'Activated Rider',
      targetRef: r.id,
      previousValue: r.isActive ? 'Active' : 'Inactive',
      updatedValue: !r.isActive ? 'Active' : 'Inactive',
    );
  }

  void approveRequest(String requestId, String adminName) {
    _db.adminApproveRequest(requestId: requestId, adminName: adminName);
  }

  void rejectRequest(String requestId, String reason, String adminName) {
    if (reason.trim().isEmpty) {
      throw const ApiException(
        message: 'A rejection reason is required.',
        statusCode: 400,
      );
    }
    _db.adminRejectRequest(
      requestId: requestId,
      reason: reason.trim(),
      adminName: adminName,
    );
  }

  /// Validates rider eligibility, schedule conflicts, and duplicate assignments
  /// before assigning/reassigning a request.
  void assignRider({
    required String requestId,
    required String riderId,
    required String adminName,
  }) {
    final reqIdx = _db.requests.indexWhere((r) => r.id == requestId);
    if (reqIdx == -1) {
      throw const ApiException(message: 'Request not found.', statusCode: 404);
    }
    final req = _db.requests[reqIdx];
    if (req.status == RequestStatus.completed ||
        req.status == RequestStatus.cancelled) {
      throw const ApiException(
        message: 'Completed or cancelled requests cannot be assigned.',
        statusCode: 400,
      );
    }

    final rider = _db.managedRiders.where((r) => r.id == riderId).firstOrNull;
    if (rider == null || !rider.isActive) {
      throw const ApiException(
        message: 'Selected rider account is not active.',
        statusCode: 400,
      );
    }
    if (rider.approvalStatus != RiderApprovalStatus.approved) {
      throw const ApiException(
        message: 'Only approved riders can receive assignments.',
        statusCode: 403,
      );
    }
    if (rider.availability != RiderAvailability.available) {
      throw ApiException(
        message: 'Rider ${rider.fullName} is currently ${rider.availability.label}.',
        statusCode: 409,
      );
    }
    if (req.riderId == riderId && req.status == RequestStatus.riderAssigned) {
      throw const ApiException(
        message: 'Duplicate assignment: This rider is already assigned.',
        statusCode: 409,
      );
    }

    // Check schedule conflicts for that rider
    final hasConflict = _db.requests.any(
      (other) =>
          other.id != req.id &&
          other.riderId == riderId &&
          other.status != RequestStatus.completed &&
          other.status != RequestStatus.cancelled &&
          other.scheduledDate.year == req.scheduledDate.year &&
          other.scheduledDate.month == req.scheduledDate.month &&
          other.scheduledDate.day == req.scheduledDate.day &&
          other.scheduledTimeSlot == req.scheduledTimeSlot,
    );
    if (hasConflict) {
      throw ApiException(
        message:
            'Schedule conflict: ${rider.fullName} already has a task at ${req.scheduledTimeSlot}.',
        statusCode: 409,
      );
    }

    _db.adminAssignRequest(requestId: requestId, riderId: riderId);
  }

  void rescheduleRequest({
    required String requestId,
    required DateTime newDate,
    required String newTimeSlot,
    required String adminName,
  }) {
    _db.adminRescheduleRequest(
      requestId: requestId,
      newDate: newDate,
      newTimeSlot: newTimeSlot,
      adminName: adminName,
    );
  }

  void updatePaymentStatus({
    required String transactionId,
    required AdminPaymentStatus status,
    required String adminName,
  }) {
    final idx = _db.payments.indexWhere(
      (p) => p.transactionId == transactionId,
    );
    if (idx == -1) return;
    final p = _db.payments[idx];
    final prev = p.status.label;
    _db.payments[idx] = p.copyWith(status: status);
    _db.recordActivity(
      adminName: adminName,
      action: 'Updated Payment Status',
      targetRef: transactionId,
      previousValue: prev,
      updatedValue: status.label,
    );
  }

  void updatePricingRule(PricingServiceRuleModel updated, String adminName) {
    final idx = _db.pricingRules.indexWhere((r) => r.id == updated.id);
    if (idx == -1) {
      _db.pricingRules.add(updated);
      _db.recordActivity(
        adminName: adminName,
        action: 'Added Service Rule',
        targetRef: updated.name,
        updatedValue: 'Base ₱${updated.baseFee.toStringAsFixed(0)}',
      );
    } else {
      final prev = _db.pricingRules[idx];
      _db.pricingRules[idx] = updated;
      _db.recordActivity(
        adminName: adminName,
        action: 'Updated Pricing Rule',
        targetRef: updated.name,
        previousValue: 'Base ₱${prev.baseFee.toStringAsFixed(0)}',
        updatedValue: 'Base ₱${updated.baseFee.toStringAsFixed(0)}',
      );
    }
  }

  void recordRiderPayout({
    required String riderId,
    required double amount,
    required String adminName,
  }) {
    final idx = _db.managedRiders.indexWhere((r) => r.id == riderId);
    if (idx == -1) return;
    final r = _db.managedRiders[idx];
    _db.managedRiders[idx] = r.copyWith(paidEarnings: r.paidEarnings + amount);
    _db.recordActivity(
      adminName: adminName,
      action: 'Recorded Rider Payout',
      targetRef: r.id,
      previousValue: '₱${r.paidEarnings.toStringAsFixed(2)}',
      updatedValue: '₱${(r.paidEarnings + amount).toStringAsFixed(2)}',
    );
  }

  void respondToReview({
    required String reviewId,
    required String response,
    required bool markResolved,
    required String adminName,
  }) {
    if (response.trim().isNotEmpty) {
      _db.adminReviewResponses[reviewId] = response.trim();
    }
    if (markResolved) {
      _db.resolvedReviewIds.add(reviewId);
    }
    _db.recordActivity(
      adminName: adminName,
      action: markResolved ? 'Resolved Feedback' : 'Responded to Feedback',
      targetRef: reviewId,
      updatedValue: response.trim(),
    );
  }

  void sendAnnouncement({
    required String title,
    required String message,
    required String audience,
    required String adminName,
  }) {
    final notif = NotificationModel(
      id: 'ANN-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      message: message.trim(),
      category: NotificationCategory.submitted,
      createdAt: DateTime.now(),
      isRead: false,
    );
    if (audience == 'All' || audience == 'Customers') {
      _db.customerNotifications.insert(0, notif);
    }
    if (audience == 'All' || audience == 'Riders') {
      _db.riderNotifications.insert(0, notif);
    }
    _db.adminNotifications.insert(0, notif);
    _db.recordActivity(
      adminName: adminName,
      action: 'Sent Announcement ($audience)',
      targetRef: title.trim(),
    );
  }

  void updateSettings(SystemSettingsModel settings, String adminName) {
    _db.systemSettings = settings;
    _db.recordActivity(
      adminName: adminName,
      action: 'Updated System Settings',
      targetRef: 'System Config',
      updatedValue: settings.operatingHours,
    );
  }
}
