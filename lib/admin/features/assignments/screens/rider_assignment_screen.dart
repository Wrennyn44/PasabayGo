import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/status_badge.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 07: Rider Assignment Screen
class RiderAssignmentScreen extends StatefulWidget {
  const RiderAssignmentScreen({super.key});

  @override
  State<RiderAssignmentScreen> createState() => _RiderAssignmentScreenState();
}

class _RiderAssignmentScreenState extends State<RiderAssignmentScreen> {
  String? _selectedRequestId;

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final adminName =
        context.watch<AdminAuthProvider>().currentAdmin?.fullName ?? 'Admin';

    final assignableRequests = dash.requests
        .where(
          (r) =>
              r.status == RequestStatus.approved ||
              r.status == RequestStatus.riderAssigned,
        )
        .toList();

    final selectedReq = assignableRequests
        .where((r) => r.id == _selectedRequestId)
        .firstOrNull ??
        assignableRequests.firstOrNull;

    final availableRiders = dash.eligibleRiders;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rider Assignment',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Assign approved requests to eligible, available riders with schedule conflict checks.',
            style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 18),
          if (assignableRequests.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No approved requests awaiting rider assignment.',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                ),
              ),
            )
          else ...[
            DropdownButtonFormField<String>(
              initialValue: selectedReq?.id,
              decoration: const InputDecoration(
                labelText: 'Select Approved / Assigned Request',
              ),
              items: assignableRequests
                  .map(
                    (r) => DropdownMenuItem(
                      value: r.id,
                      child: Text(
                        '${r.id} • ${r.serviceName} (${r.customerName}) - ${r.status.label}',
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedRequestId = v),
            ),
            if (selectedReq != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          selectedReq.id,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                        const Spacer(),
                        StatusBadge(status: selectedReq.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Pickup: ${selectedReq.pickupAddress}'),
                    Text('Destination: ${selectedReq.destinationAddress}'),
                    Text(
                      'Schedule: ${DateFormat('MMM d, y').format(selectedReq.scheduledDate)} • ${selectedReq.scheduledTimeSlot}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Eligible Available Riders',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 10),
              ...availableRiders.map((rider) {
                final taskCount = dash.requests
                    .where((r) => r.riderId == rider.id && r.status.isOngoing)
                    .length;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.lightPurpleTint,
                        child: Text(
                          rider.fullName[0],
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${rider.fullName} (${rider.id})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${rider.vehicleType} • ★ ${rider.rating.toStringAsFixed(1)} • $taskCount active tasks',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          final ok = dash.assignRider(
                            requestId: selectedReq.id,
                            riderId: rider.id,
                            adminName: adminName,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Assigned ${rider.fullName} to ${selectedReq.id}.'
                                    : (dash.lastError ?? 'Assignment failed.'),
                              ),
                              backgroundColor:
                                  ok ? AppColors.success : AppColors.error,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(110, 40),
                          backgroundColor: AppColors.accentOrange,
                        ),
                        child: Text(
                          selectedReq.riderId == null ? 'Assign' : 'Reassign',
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );
  }
}
