import '../../models/request_model.dart';

/// Controlled rider task statuses matching Section 4 of the Rider specification.
enum RiderTaskStatus {
  assigned('Assigned'),
  accepted('Accepted'),
  arrivedAtPickup('Arrived at Pickup'),
  pickedUp('Picked Up'),
  inProgress('In Progress'),
  outForDelivery('Out for Delivery'),
  arrivedAtDestination('Arrived at Destination'),
  completed('Completed'),
  declined('Declined'),
  cancelled('Cancelled'),
  failed('Failed / Unable to Complete');

  const RiderTaskStatus(this.label);
  final String label;

  bool get isNewAssignment => this == assigned;

  bool get isOngoing =>
      this == accepted ||
      this == arrivedAtPickup ||
      this == pickedUp ||
      this == inProgress ||
      this == outForDelivery ||
      this == arrivedAtDestination;

  bool get isTerminal =>
      this == completed ||
      this == declined ||
      this == cancelled ||
      this == failed;

  /// Maps Rider task status to the shared Customer/Admin [RequestStatus].
  RequestStatus toSharedRequestStatus() {
    switch (this) {
      case RiderTaskStatus.assigned:
        return RequestStatus.riderAssigned;
      case RiderTaskStatus.accepted:
        return RequestStatus.riderAccepted;
      case RiderTaskStatus.arrivedAtPickup:
      case RiderTaskStatus.pickedUp:
      case RiderTaskStatus.inProgress:
      case RiderTaskStatus.outForDelivery:
      case RiderTaskStatus.arrivedAtDestination:
        return RequestStatus.inProgress;
      case RiderTaskStatus.completed:
        return RequestStatus.completed;
      case RiderTaskStatus.declined:
      case RiderTaskStatus.cancelled:
      case RiderTaskStatus.failed:
        return RequestStatus.cancelled;
    }
  }

  /// Maps shared [RequestStatus] into the corresponding [RiderTaskStatus].
  static RiderTaskStatus fromRequestStatus(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
      case RequestStatus.underReview:
      case RequestStatus.approved:
      case RequestStatus.riderAssigned:
        return RiderTaskStatus.assigned;
      case RequestStatus.riderAccepted:
        return RiderTaskStatus.accepted;
      case RequestStatus.inProgress:
        return RiderTaskStatus.inProgress;
      case RequestStatus.completed:
        return RiderTaskStatus.completed;
      case RequestStatus.cancelled:
        return RiderTaskStatus.cancelled;
    }
  }

  /// Enforces valid controlled status transitions per service type.
  bool canTransitionTo(RiderTaskStatus next, {required RequestType type}) {
    if (next == failed) {
      return isOngoing;
    }
    switch (this) {
      case RiderTaskStatus.assigned:
        return next == accepted || next == declined;
      case RiderTaskStatus.accepted:
        return next == arrivedAtPickup;
      case RiderTaskStatus.arrivedAtPickup:
        return type == RequestType.localDelivery
            ? next == pickedUp
            : (next == inProgress || next == pickedUp);
      case RiderTaskStatus.pickedUp:
        return next == inProgress || next == outForDelivery;
      case RiderTaskStatus.inProgress:
        return next == outForDelivery || next == arrivedAtDestination;
      case RiderTaskStatus.outForDelivery:
        return next == arrivedAtDestination;
      case RiderTaskStatus.arrivedAtDestination:
        return next == completed;
      case RiderTaskStatus.completed:
      case RiderTaskStatus.declined:
      case RiderTaskStatus.cancelled:
      case RiderTaskStatus.failed:
        return false;
    }
  }
}

/// Rider-facing task entity synchronized with the shared [RequestModel].
class RiderTaskModel {
  const RiderTaskModel({
    required this.requestId,
    required this.riderId,
    required this.type,
    required this.serviceName,
    required this.customerName,
    required this.customerPhone,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.scheduledDate,
    required this.scheduledTimeSlot,
    required this.assignedAt,
    required this.status,
    required this.estimatedCustomerFee,
    required this.riderEarnings,
    this.completedAt,
    this.distanceEstimateKm,
    this.itemCategory,
    this.itemDescription,
    this.packageSize,
    this.storeName,
    this.itemsList,
    this.estimatedBudget,
    this.specialInstructions,
    this.referenceImagePath,
    this.pickupProofPath,
    this.receiptProofPath,
    this.completionProofPath,
    this.declineOrFailureReason,
  });

  final String requestId;
  final String riderId;
  final RequestType type;
  final String serviceName;
  final String customerName;
  final String customerPhone;
  final String pickupAddress;
  final String destinationAddress;
  final DateTime scheduledDate;
  final String scheduledTimeSlot;
  final DateTime assignedAt;
  final RiderTaskStatus status;
  final double estimatedCustomerFee;
  final double riderEarnings;
  final DateTime? completedAt;
  final double? distanceEstimateKm;

  // Delivery details
  final String? itemCategory;
  final String? itemDescription;
  final PackageSize? packageSize;

  // Errand details
  final String? storeName;
  final String? itemsList;
  final double? estimatedBudget;

  final String? specialInstructions;
  final String? referenceImagePath;
  final String? pickupProofPath;
  final String? receiptProofPath;
  final String? completionProofPath;
  final String? declineOrFailureReason;

  /// Builds a [RiderTaskModel] from a shared [RequestModel] assigned to a rider.
  factory RiderTaskModel.fromRequest(
    RequestModel req, {
    RiderTaskStatus? overrideStatus,
    String? pickupProofPath,
    String? receiptProofPath,
    String? completionProofPath,
    DateTime? completedAt,
    String? declineOrFailureReason,
  }) {
    final effectiveStatus =
        overrideStatus ?? RiderTaskStatus.fromRequestStatus(req.status);
    // Backend-approved rider payout calculation (80% of service/delivery fee)
    final earnings = (req.totalEstimatedAmount * 0.80);

    return RiderTaskModel(
      requestId: req.id,
      riderId: req.riderId ?? '',
      type: req.type,
      serviceName: req.serviceName,
      customerName: req.customerName,
      customerPhone: req.customerPhone,
      pickupAddress: req.pickupAddress,
      destinationAddress: req.destinationAddress,
      scheduledDate: req.scheduledDate,
      scheduledTimeSlot: req.scheduledTimeSlot,
      assignedAt: req.createdAt,
      status: effectiveStatus,
      estimatedCustomerFee: req.totalEstimatedAmount,
      riderEarnings: double.parse(earnings.toStringAsFixed(2)),
      completedAt: completedAt ??
          (effectiveStatus == RiderTaskStatus.completed ? DateTime.now() : null),
      distanceEstimateKm: req.type == RequestType.localDelivery ? 4.2 : 3.1,
      itemCategory: req.itemCategory,
      itemDescription: req.itemDescription,
      packageSize: req.packageSize,
      storeName: req.storeName,
      itemsList: req.itemsList,
      estimatedBudget: req.estimatedBudget,
      specialInstructions: req.specialInstructions,
      referenceImagePath: req.imagePath,
      pickupProofPath: pickupProofPath,
      receiptProofPath: receiptProofPath,
      completionProofPath: completionProofPath,
      declineOrFailureReason:
          declineOrFailureReason ?? req.cancellationReason,
    );
  }

  RiderTaskModel copyWith({
    RiderTaskStatus? status,
    DateTime? completedAt,
    String? pickupProofPath,
    String? receiptProofPath,
    String? completionProofPath,
    String? declineOrFailureReason,
  }) {
    return RiderTaskModel(
      requestId: requestId,
      riderId: riderId,
      type: type,
      serviceName: serviceName,
      customerName: customerName,
      customerPhone: customerPhone,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      scheduledDate: scheduledDate,
      scheduledTimeSlot: scheduledTimeSlot,
      assignedAt: assignedAt,
      status: status ?? this.status,
      estimatedCustomerFee: estimatedCustomerFee,
      riderEarnings: riderEarnings,
      completedAt: completedAt ?? this.completedAt,
      distanceEstimateKm: distanceEstimateKm,
      itemCategory: itemCategory,
      itemDescription: itemDescription,
      packageSize: packageSize,
      storeName: storeName,
      itemsList: itemsList,
      estimatedBudget: estimatedBudget,
      specialInstructions: specialInstructions,
      referenceImagePath: referenceImagePath,
      pickupProofPath: pickupProofPath ?? this.pickupProofPath,
      receiptProofPath: receiptProofPath ?? this.receiptProofPath,
      completionProofPath: completionProofPath ?? this.completionProofPath,
      declineOrFailureReason:
          declineOrFailureReason ?? this.declineOrFailureReason,
    );
  }
}
