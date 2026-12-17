import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/rider/models/rider_profile_model.dart';

/// Authenticated administrator user model.
class AdminUserModel {
  const AdminUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.roleTitle,
    this.profileImagePath,
  });

  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String roleTitle;
  final String? profileImagePath;

  AdminUserModel copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? roleTitle,
    String? profileImagePath,
  }) {
    return AdminUserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      roleTitle: roleTitle ?? this.roleTitle,
      profileImagePath: profileImagePath ?? this.profileImagePath,
    );
  }
}

/// Customer account record managed by Administrators (excludes password).
class CustomerRecordModel {
  const CustomerRecordModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.homeAddress,
    required this.registeredAt,
    required this.isActive,
  });

  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String homeAddress;
  final DateTime registeredAt;
  final bool isActive;

  CustomerRecordModel copyWith({bool? isActive}) {
    return CustomerRecordModel(
      id: id,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      homeAddress: homeAddress,
      registeredAt: registeredAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

enum RiderApprovalStatus {
  pendingVerification('Pending Verification'),
  approved('Approved'),
  rejected('Rejected'),
  suspended('Suspended');

  const RiderApprovalStatus(this.label);
  final String label;
}

/// Rider management record combining profile, vehicle, approval, and earnings.
class ManagedRiderModel {
  const ManagedRiderModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.vehicleType,
    required this.plateNumber,
    required this.availability,
    required this.approvalStatus,
    required this.isActive,
    required this.rating,
    required this.completedDeliveries,
    required this.paidEarnings,
  });

  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String vehicleType;
  final String plateNumber;
  final RiderAvailability availability;
  final RiderApprovalStatus approvalStatus;
  final bool isActive;
  final double rating;
  final int completedDeliveries;
  final double paidEarnings;

  bool get isEligibleForAssignment =>
      isActive &&
      approvalStatus == RiderApprovalStatus.approved &&
      availability == RiderAvailability.available;

  ManagedRiderModel copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? vehicleType,
    String? plateNumber,
    RiderAvailability? availability,
    RiderApprovalStatus? approvalStatus,
    bool? isActive,
    double? paidEarnings,
  }) {
    return ManagedRiderModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      plateNumber: plateNumber ?? this.plateNumber,
      availability: availability ?? this.availability,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      isActive: isActive ?? this.isActive,
      rating: rating,
      completedDeliveries: completedDeliveries,
      paidEarnings: paidEarnings ?? this.paidEarnings,
    );
  }
}

enum AdminPaymentStatus {
  pending('Pending'),
  completed('Completed'),
  failed('Failed'),
  refunded('Refunded');

  const AdminPaymentStatus(this.label);
  final String label;
}

/// Customer payment transaction record.
class PaymentRecordModel {
  const PaymentRecordModel({
    required this.transactionId,
    required this.requestId,
    required this.customerName,
    required this.method,
    required this.amount,
    required this.transactionDate,
    required this.status,
  });

  final String transactionId;
  final String requestId;
  final String customerName;
  final PaymentMethod method;
  final double amount;
  final DateTime transactionDate;
  final AdminPaymentStatus status;

  PaymentRecordModel copyWith({AdminPaymentStatus? status}) {
    return PaymentRecordModel(
      transactionId: transactionId,
      requestId: requestId,
      customerName: customerName,
      method: method,
      amount: amount,
      transactionDate: transactionDate,
      status: status ?? this.status,
    );
  }
}

/// Configurable service & pricing rule.
class PricingServiceRuleModel {
  const PricingServiceRuleModel({
    required this.id,
    required this.name,
    required this.type,
    required this.baseFee,
    required this.distanceFeePerKm,
    required this.sizeSurcharge,
    required this.additionalCharge,
    required this.isEnabled,
    required this.zoneName,
  });

  final String id;
  final String name;
  final RequestType type;
  final double baseFee;
  final double distanceFeePerKm;
  final double sizeSurcharge;
  final double additionalCharge;
  final bool isEnabled;
  final String zoneName;

  PricingServiceRuleModel copyWith({
    String? name,
    double? baseFee,
    double? distanceFeePerKm,
    double? sizeSurcharge,
    double? additionalCharge,
    bool? isEnabled,
    String? zoneName,
  }) {
    return PricingServiceRuleModel(
      id: id,
      name: name ?? this.name,
      type: type,
      baseFee: baseFee ?? this.baseFee,
      distanceFeePerKm: distanceFeePerKm ?? this.distanceFeePerKm,
      sizeSurcharge: sizeSurcharge ?? this.sizeSurcharge,
      additionalCharge: additionalCharge ?? this.additionalCharge,
      isEnabled: isEnabled ?? this.isEnabled,
      zoneName: zoneName ?? this.zoneName,
    );
  }
}

/// Immutable audit log entry recorded on administrative actions.
class ActivityLogModel {
  const ActivityLogModel({
    required this.id,
    required this.adminName,
    required this.action,
    required this.targetRef,
    required this.timestamp,
    this.previousValue,
    this.updatedValue,
  });

  final String id;
  final String adminName;
  final String action;
  final String targetRef;
  final DateTime timestamp;
  final String? previousValue;
  final String? updatedValue;
}

/// System-wide configuration managed by authorized administrators.
class SystemSettingsModel {
  const SystemSettingsModel({
    required this.operatingHours,
    required this.serviceAreas,
    required this.bookingEnabled,
  });

  final String operatingHours;
  final List<String> serviceAreas;
  final bool bookingEnabled;

  SystemSettingsModel copyWith({
    String? operatingHours,
    List<String>? serviceAreas,
    bool? bookingEnabled,
  }) {
    return SystemSettingsModel(
      operatingHours: operatingHours ?? this.operatingHours,
      serviceAreas: serviceAreas ?? this.serviceAreas,
      bookingEnabled: bookingEnabled ?? this.bookingEnabled,
    );
  }
}
