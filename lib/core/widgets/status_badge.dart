import 'package:flutter/material.dart';
import '../../models/request_model.dart';
import '../constants/app_colors.dart';

/// Semantic pill badge displaying a [RequestStatus].
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (status) {
      RequestStatus.pending => (
          AppColors.lightWarningTint,
          AppColors.warning,
        ),
      RequestStatus.underReview => (
          AppColors.lightInfoTint,
          AppColors.info,
        ),
      RequestStatus.approved ||
      RequestStatus.riderAssigned ||
      RequestStatus.riderAccepted => (
          AppColors.lightPurpleTint,
          AppColors.primaryPurple,
        ),
      RequestStatus.inProgress => (
          AppColors.lightOrangeTint,
          AppColors.accentOrange,
        ),
      RequestStatus.completed => (
          AppColors.lightSuccessTint,
          AppColors.success,
        ),
      RequestStatus.cancelled => (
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
