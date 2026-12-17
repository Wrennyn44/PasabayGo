import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

enum RiderAvailability {
  available('Available', AppColors.success, AppColors.lightSuccessTint),
  busy('Busy', AppColors.accentOrange, AppColors.lightOrangeTint),
  offline('Offline', AppColors.secondaryText, Color(0xFFEEEEF2));

  const RiderAvailability(this.label, this.color, this.tintColor);
  final String label;
  final Color color;
  final Color tintColor;

  static RiderAvailability fromString(String value) {
    return RiderAvailability.values.firstWhere(
      (e) => e.name == value || e.label.toLowerCase() == value.toLowerCase(),
      orElse: () => RiderAvailability.available,
    );
  }
}

/// Vehicle information submitted by the rider for administrator approval.
class VehicleInfoModel {
  const VehicleInfoModel({
    required this.vehicleType,
    required this.brand,
    required this.model,
    required this.plateNumber,
    required this.color,
    this.approvalStatus = 'Approved',
  });

  final String vehicleType;
  final String brand;
  final String model;
  final String plateNumber;
  final String color;
  final String approvalStatus;

  String get displaySummary => '$brand $model ($plateNumber)';

  VehicleInfoModel copyWith({
    String? vehicleType,
    String? brand,
    String? model,
    String? plateNumber,
    String? color,
    String? approvalStatus,
  }) {
    return VehicleInfoModel(
      vehicleType: vehicleType ?? this.vehicleType,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      plateNumber: plateNumber ?? this.plateNumber,
      color: color ?? this.color,
      approvalStatus: approvalStatus ?? this.approvalStatus,
    );
  }

  factory VehicleInfoModel.fromJson(Map<String, dynamic> json) {
    return VehicleInfoModel(
      vehicleType: json['vehicle_type'] as String? ?? 'Motorcycle',
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String? ?? '',
      plateNumber: json['plate_number'] as String? ?? '',
      color: json['color'] as String? ?? '',
      approvalStatus: json['approval_status'] as String? ?? 'Approved',
    );
  }

  Map<String, dynamic> toJson() => {
        'vehicle_type': vehicleType,
        'brand': brand,
        'model': model,
        'plate_number': plateNumber,
        'color': color,
        'approval_status': approvalStatus,
      };
}

/// Authenticated rider profile aligned with `/api/riders/profile/`.
class RiderProfileModel {
  const RiderProfileModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.isApproved,
    required this.verificationStatus,
    required this.availability,
    required this.rating,
    required this.totalCompletedTasks,
    required this.vehicle,
    this.profileImagePath,
  });

  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final bool isApproved;
  final String verificationStatus;
  final RiderAvailability availability;
  final double rating;
  final int totalCompletedTasks;
  final VehicleInfoModel vehicle;
  final String? profileImagePath;

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : fullName;
  }

  RiderProfileModel copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    bool? isApproved,
    String? verificationStatus,
    RiderAvailability? availability,
    double? rating,
    int? totalCompletedTasks,
    VehicleInfoModel? vehicle,
    String? profileImagePath,
    bool clearProfileImage = false,
  }) {
    return RiderProfileModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isApproved: isApproved ?? this.isApproved,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      availability: availability ?? this.availability,
      rating: rating ?? this.rating,
      totalCompletedTasks: totalCompletedTasks ?? this.totalCompletedTasks,
      vehicle: vehicle ?? this.vehicle,
      profileImagePath: clearProfileImage
          ? null
          : (profileImagePath ?? this.profileImagePath),
    );
  }

  factory RiderProfileModel.fromJson(Map<String, dynamic> json) {
    return RiderProfileModel(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      isApproved: json['is_approved'] as bool? ?? false,
      verificationStatus:
          json['verification_status'] as String? ?? 'Pending Review',
      availability: RiderAvailability.fromString(
        json['availability'] as String? ?? 'available',
      ),
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      totalCompletedTasks: json['total_completed_tasks'] as int? ?? 0,
      vehicle: VehicleInfoModel.fromJson(
        json['vehicle'] as Map<String, dynamic>? ?? {},
      ),
      profileImagePath: json['profile_image'] as String?,
    );
  }
}
