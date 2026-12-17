import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/core/widgets/status_badge.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 06: Request Approval Screen
class RequestApprovalScreen extends StatelessWidget {
  const RequestApprovalScreen({super.key});

  void _promptReject(
    BuildContext context,
    RequestModel req,
    AdminDashboardProvider dash,
    String adminName,
  ) {
    final ctrl = TextEditingController();
    final key = GlobalKey<FormState>();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reject ${req.id}'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: ctrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Rejection Reason (Required)',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Reason required.' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              if (!key.currentState!.validate()) return;
              dash.rejectRequest(req.id, ctrl.text, adminName);
              Navigator.pop(ctx);
            },
            child: const Text('Reject Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final adminName =
        context.watch<AdminAuthProvider>().currentAdmin?.fullName ?? 'Admin';
    final pending = dash.requests
        .where(
          (r) =>
              r.status == RequestStatus.pending ||
              r.status == RequestStatus.underReview,
        )
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Request Approvals',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Verify service details, requested schedule, and estimated fees before approving for rider assignment.',
            style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 18),
          if (pending.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Text(
                  'No pending requests waiting for approval.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
            )
          else
            ...pending.map(
              (req) => Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${req.id} • ${req.serviceName}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                        const Spacer(),
                        StatusBadge(status: req.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Customer: ${req.customerName} (${req.customerPhone})'),
                    Text('Pickup: ${req.pickupAddress}'),
                    Text('Destination: ${req.destinationAddress}'),
                    Text(
                      'Schedule: ${DateFormat('MMM d, y').format(req.scheduledDate)} • ${req.scheduledTimeSlot}',
                    ),
                    Text(
                      'Estimated Fee: ${AppStrings.currencySymbol}${req.totalEstimatedAmount.toStringAsFixed(2)} (${req.paymentMethod.label})',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () =>
                              _promptReject(context, req, dash, adminName),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(120, 42),
                            side: const BorderSide(color: AppColors.error),
                          ),
                          child: const Text(
                            'Reject',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            dash.approveRequest(req.id, adminName);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${req.id} approved and ready for rider assignment.',
                                ),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(160, 42),
                            backgroundColor: AppColors.success,
                          ),
                          child: const Text('Approve Request'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
