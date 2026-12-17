import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../models/task_model.dart';

/// Semantic pill badge displaying a [RiderTaskStatus].
class RiderTaskStatusBadge extends StatelessWidget {
  const RiderTaskStatusBadge({super.key, required this.status});

  final RiderTaskStatus status;

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (status) {
      RiderTaskStatus.assigned => (
          AppColors.lightWarningTint,
          AppColors.warning,
        ),
      RiderTaskStatus.accepted ||
      RiderTaskStatus.arrivedAtPickup ||
      RiderTaskStatus.pickedUp => (
          AppColors.lightPurpleTint,
          AppColors.primaryPurple,
        ),
      RiderTaskStatus.inProgress ||
      RiderTaskStatus.outForDelivery ||
      RiderTaskStatus.arrivedAtDestination => (
          AppColors.lightOrangeTint,
          AppColors.accentOrange,
        ),
      RiderTaskStatus.completed => (
          AppColors.lightSuccessTint,
          AppColors.success,
        ),
      RiderTaskStatus.declined ||
      RiderTaskStatus.cancelled ||
      RiderTaskStatus.failed => (
          AppColors.lightErrorTint,
          AppColors.error,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
