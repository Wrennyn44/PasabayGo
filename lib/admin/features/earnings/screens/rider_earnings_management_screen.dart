import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 12: Rider Earnings Management
class RiderEarningsManagementScreen extends StatelessWidget {
  const RiderEarningsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final adminName =
        context.watch<AdminAuthProvider>().currentAdmin?.fullName ?? 'Admin';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rider Earnings Management',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Review rider earnings calculated from completed requests and record approved payouts.',
            style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 16),
          ...dash.riders.map((rider) {
            final completedForRider = dash.requests
                .where(
                  (r) =>
                      r.riderId == rider.id &&
                      r.status == RequestStatus.completed,
                )
                .toList();
            final calculatedTotal = completedForRider.fold<double>(
              0,
              (sum, r) => sum + (r.totalEstimatedAmount * 0.80),
            );
            final pendingPayout = calculatedTotal > 0 ? calculatedTotal : 0.0;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rider.fullName} (${rider.id})',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Completed Tasks: ${rider.completedDeliveries} • '
                          'Paid Earnings: ${AppStrings.currencySymbol}${rider.paidEarnings.toStringAsFixed(2)} • '
                          'Current Cycle: ${AppStrings.currencySymbol}${pendingPayout.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: pendingPayout <= 0
                        ? null
                        : () {
                            dash.recordPayout(
                              rider.id,
                              pendingPayout,
                              adminName,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Recorded payout of ${AppStrings.currencySymbol}${pendingPayout.toStringAsFixed(2)} for ${rider.fullName}.',
                                ),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      minimumSize: const Size(140, 40),
                    ),
                    child: const Text('Record Payout'),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
