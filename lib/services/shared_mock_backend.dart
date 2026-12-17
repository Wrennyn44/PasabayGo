import '../admin/models/admin_models.dart';
import '../models/notification_model.dart';
import '../models/request_model.dart';
import '../models/review_model.dart';
import '../models/rider_model.dart';
import '../rider/models/rider_profile_model.dart';

/// Shared in-memory mock backend synchronizing Customer, Rider, and Admin
/// workflows when [ApiClient.useMockBackend] is `true`.
class SharedMockBackend {
  SharedMockBackend._internal() {
    seedDefaults();
  }

  static final SharedMockBackend instance = SharedMockBackend._internal();

  int _sequenceCounter = 1045;
  final List<RequestModel> requests = [];
  final List<NotificationModel> customerNotifications = [];
  final List<NotificationModel> riderNotifications = [];
  final List<NotificationModel> adminNotifications = [];
  final List<ReviewModel> reviews = [];

  // Shared Administrator collections
  final List<CustomerRecordModel> customers = [];
  final List<ManagedRiderModel> managedRiders = [];
  final Map<String, RiderModel> riders = {};
  final List<PaymentRecordModel> payments = [];
  final List<PricingServiceRuleModel> pricingRules = [];
  final List<ActivityLogModel> activityLogs = [];
  final Map<String, String> adminReviewResponses = {};
  final Set<String> resolvedReviewIds = {};
  SystemSettingsModel systemSettings = const SystemSettingsModel(
    operatingHours: '7:00 AM - 9:00 PM Daily',
    serviceAreas: [
      'Quezon City',
      'Manila',
      'Makati City',
      'Pasig City',
      'Mandaluyong City',
    ],
    bookingEnabled: true,
  );

  /// Resets collections to clean empty operational state while keeping
  /// service pricing rules and system settings ready.
  void seedDefaults() {
    _sequenceCounter = 1000;

    requests.clear();
    customerNotifications.clear();
    riderNotifications.clear();
    reviews.clear();
    customers.clear();
    managedRiders.clear();
    riders.clear();
    payments.clear();
    adminNotifications.clear();
    activityLogs.clear();

    pricingRules
      ..clear()
      ..addAll([
        const PricingServiceRuleModel(
          id: 'srv_pkg',
          name: 'Package Delivery',
          type: RequestType.localDelivery,
          baseFee: 75,
          distanceFeePerKm: 12,
          sizeSurcharge: 30,
          additionalCharge: 0,
          isEnabled: true,
          zoneName: 'Metro Manila Core',
        ),
        const PricingServiceRuleModel(
          id: 'srv_doc',
          name: 'Document Delivery',
          type: RequestType.localDelivery,
          baseFee: 65,
          distanceFeePerKm: 10,
          sizeSurcharge: 15,
          additionalCharge: 0,
          isEnabled: true,
          zoneName: 'Metro Manila Core',
        ),
        const PricingServiceRuleModel(
          id: 'srv_err_groc',
          name: 'Grocery Shopping',
          type: RequestType.errandService,
          baseFee: 95,
          distanceFeePerKm: 12,
          sizeSurcharge: 0,
          additionalCharge: 25,
          isEnabled: true,
          zoneName: 'Metro Manila Core',
        ),
        const PricingServiceRuleModel(
          id: 'srv_err_med',
          name: 'Medicine Pickup',
          type: RequestType.errandService,
          baseFee: 85,
          distanceFeePerKm: 10,
          sizeSurcharge: 0,
          additionalCharge: 25,
          isEnabled: true,
          zoneName: 'Metro Manila Core',
        ),
      ]);
  }

  String nextRequestId() {
    _sequenceCounter++;
    return 'PBG-2026-$_sequenceCounter';
  }

  /// Records a newly registered or Google-authenticated Customer with their email
  /// so the Administrator Dashboard immediately sees the account.
  void recordCustomerAccount({
    required String id,
    required String fullName,
    required String email,
    required String phoneNumber,
    required String homeAddress,
    String authProvider = 'Email',
  }) {
    final normalized = email.trim().toLowerCase();
    final exists = customers.any((c) => c.email.toLowerCase() == normalized);
    if (!exists) {
      customers.insert(
        0,
        CustomerRecordModel(
          id: id,
          fullName: fullName.trim(),
          email: email.trim(),
          phoneNumber: phoneNumber.trim(),
          homeAddress: homeAddress.trim(),
          registeredAt: DateTime.now(),
          isActive: true,
        ),
      );
      adminNotifications.insert(
        0,
        NotificationModel(
          id: 'ANOTIF-${DateTime.now().millisecondsSinceEpoch}',
          title: 'New Customer Registered ($authProvider)',
          message: '$fullName ($email) created a customer account.',
          category: NotificationCategory.submitted,
          createdAt: DateTime.now(),
          isRead: false,
        ),
      );
    }
  }

  /// Records a newly registered or Google-authenticated Rider with their email
  /// so the Administrator Dashboard immediately sees the account.
  void recordRiderAccount({
    required String id,
    required String fullName,
    required String email,
    required String phoneNumber,
    required String vehicleType,
    required String plateNumber,
    String authProvider = 'Email',
  }) {
    final normalized = email.trim().toLowerCase();
    final exists = managedRiders.any((r) => r.email.toLowerCase() == normalized);
    if (!exists) {
      managedRiders.insert(
        0,
        ManagedRiderModel(
          id: id,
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
      riders[id] = RiderModel(
        id: id,
        name: fullName.trim(),
        contactNumber: phoneNumber.trim(),
        vehicleType: vehicleType.trim(),
        plateNumber: plateNumber.trim(),
        rating: 5.0,
        completedTasks: 0,
      );
      adminNotifications.insert(
        0,
        NotificationModel(
          id: 'ANOTIF-${DateTime.now().millisecondsSinceEpoch}',
          title: 'New Rider Registered ($authProvider)',
          message: '$fullName ($email) created a rider account.',
          category: NotificationCategory.submitted,
          createdAt: DateTime.now(),
          isRead: false,
        ),
      );
    }
  }

  void recordActivity({
    required String adminName,
    required String action,
    required String targetRef,
    String? previousValue,
    String? updatedValue,
  }) {
    activityLogs.insert(
      0,
      ActivityLogModel(
        id: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
        adminName: adminName,
        action: action,
        targetRef: targetRef,
        timestamp: DateTime.now(),
        previousValue: previousValue,
        updatedValue: updatedValue,
      ),
    );
  }

  /// Approves a Pending/Under Review request (eligible for rider assignment).
  void adminApproveRequest({
    required String requestId,
    String adminName = 'PASABAYGO Admin',
  }) {
    final idx = requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = requests[idx];
    final prev = req.status.label;
    requests[idx] = req.copyWith(status: RequestStatus.approved);

    customerNotifications.insert(
      0,
      NotificationModel(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Request Approved',
        message:
            'Your ${req.serviceName} request (${req.id}) has been approved by Admin.',
        category: NotificationCategory.approved,
        createdAt: DateTime.now(),
        isRead: false,
        requestId: req.id,
      ),
    );

    recordActivity(
      adminName: adminName,
      action: 'Approved Request',
      targetRef: req.id,
      previousValue: prev,
      updatedValue: RequestStatus.approved.label,
    );
  }

  /// Rejects a request with a mandatory reason.
  void adminRejectRequest({
    required String requestId,
    required String reason,
    String adminName = 'PASABAYGO Admin',
  }) {
    final idx = requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = requests[idx];
    final prev = req.status.label;
    requests[idx] = req.copyWith(
      status: RequestStatus.cancelled,
      cancellationReason: 'Rejected by Admin: $reason',
    );

    customerNotifications.insert(
      0,
      NotificationModel(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Request Rejected',
        message: 'Your request ${req.id} was rejected: $reason',
        category: NotificationCategory.rejected,
        createdAt: DateTime.now(),
        isRead: false,
        requestId: req.id,
      ),
    );

    recordActivity(
      adminName: adminName,
      action: 'Rejected Request',
      targetRef: req.id,
      previousValue: prev,
      updatedValue: 'Rejected ($reason)',
    );
  }

  /// Reschedules a request and notifies both Customer and assigned Rider.
  void adminRescheduleRequest({
    required String requestId,
    required DateTime newDate,
    required String newTimeSlot,
    String adminName = 'PASABAYGO Admin',
  }) {
    final idx = requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = requests[idx];
    final prev = '${req.scheduledDate.toIso8601String().split('T').first} ${req.scheduledTimeSlot}';
    requests[idx] = RequestModel(
      id: req.id,
      type: req.type,
      serviceName: req.serviceName,
      pickupAddress: req.pickupAddress,
      destinationAddress: req.destinationAddress,
      scheduledDate: newDate,
      scheduledTimeSlot: newTimeSlot,
      createdAt: req.createdAt,
      status: req.status,
      deliveryFee: req.deliveryFee,
      serviceCharge: req.serviceCharge,
      totalEstimatedAmount: req.totalEstimatedAmount,
      paymentMethod: req.paymentMethod,
      customerName: req.customerName,
      customerPhone: req.customerPhone,
      recipientName: req.recipientName,
      recipientContact: req.recipientContact,
      itemCategory: req.itemCategory,
      itemDescription: req.itemDescription,
      packageSize: req.packageSize,
      storeName: req.storeName,
      itemsList: req.itemsList,
      estimatedBudget: req.estimatedBudget,
      specialInstructions: req.specialInstructions,
      imagePath: req.imagePath,
      riderId: req.riderId,
      cancellationReason: req.cancellationReason,
      hasReview: req.hasReview,
    );

    customerNotifications.insert(
      0,
      NotificationModel(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Schedule Updated',
        message: 'Request ${req.id} rescheduled to $newTimeSlot.',
        category: NotificationCategory.scheduleChanged,
        createdAt: DateTime.now(),
        isRead: false,
        requestId: req.id,
      ),
    );
    if (req.riderId != null) {
      riderNotifications.insert(
        0,
        NotificationModel(
          id: 'RNOTIF-${DateTime.now().millisecondsSinceEpoch}',
          title: 'Schedule Changed',
          message: 'Admin rescheduled ${req.id} to $newTimeSlot.',
          category: NotificationCategory.scheduleChanged,
          createdAt: DateTime.now(),
          isRead: false,
          requestId: req.id,
        ),
      );
    }

    recordActivity(
      adminName: adminName,
      action: 'Rescheduled Request',
      targetRef: req.id,
      previousValue: prev,
      updatedValue: '${newDate.toIso8601String().split('T').first} $newTimeSlot',
    );
  }

  /// Simulates Administrator reviewing, approving, and assigning a request
  /// to a specific rider in the shared database.
  void adminAssignRequest({
    required String requestId,
    required String riderId,
  }) {
    final idx = requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = requests[idx];
    requests[idx] = req.copyWith(
      status: RequestStatus.riderAssigned,
      riderId: riderId,
    );

    final riderName = riders[riderId]?.name ?? 'Assigned Rider';
    customerNotifications.insert(
      0,
      NotificationModel(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Rider Assigned',
        message: '$riderName has been assigned to your ${req.serviceName} (${req.id}).',
        category: NotificationCategory.riderAssigned,
        createdAt: DateTime.now(),
        isRead: false,
        requestId: req.id,
      ),
    );
    riderNotifications.insert(
      0,
      NotificationModel(
        id: 'RNOTIF-${DateTime.now().millisecondsSinceEpoch}',
        title: 'New Task Assignment',
        message:
            'Admin assigned ${req.serviceName} (${req.id}) for ${req.customerName}.',
        category: NotificationCategory.riderAssigned,
        createdAt: DateTime.now(),
        isRead: false,
        requestId: req.id,
      ),
    );
    recordActivity(
      adminName: 'PASABAYGO Admin',
      action: 'Assigned Rider',
      targetRef: req.id,
      previousValue: req.status.label,
      updatedValue: 'Rider Assigned ($riderId)',
    );
  }

  void updateRequestStatus({
    required String requestId,
    required RequestStatus newStatus,
    String? cancellationReason,
  }) {
    final idx = requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = requests[idx];
    requests[idx] = req.copyWith(
      status: newStatus,
      cancellationReason: cancellationReason,
    );
  }
}
