import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/pasabay_map_widget.dart';
import 'package:pasabaygo/core/widgets/status_badge.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 08: Delivery and Errand Monitoring
class DeliveryMonitoringScreen extends StatelessWidget {
  const DeliveryMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final active = dash.requests
        .where(
          (r) =>
              r.status.isOngoing || r.status == RequestStatus.completed,
        )
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Delivery & Errand Monitoring',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 14),
          const PasabayMapWidget(
            height: 220,
            pickupLabel: 'Pickup / Store',
            destinationLabel: 'Destination',
          ),
          const SizedBox(height: 18),
          ...active.map(
            (r) => Container(
              margin: const EdgeInsets.only(bottom: 12),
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
                        '${r.id} • ${r.serviceName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                      const Spacer(),
                      StatusBadge(status: r.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Customer: ${r.customerName} (${r.customerPhone})'),
                  Text('Assigned Rider: ${r.riderId ?? 'Unassigned'}'),
                  Text('Route: ${r.pickupAddress} → ${r.destinationAddress}'),
                  Text('Scheduled Time: ${r.scheduledTimeSlot}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
