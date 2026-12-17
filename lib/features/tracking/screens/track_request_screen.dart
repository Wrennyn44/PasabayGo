import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/pasabay_map_widget.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/notification_model.dart';
import '../../../models/request_model.dart';
import '../../../providers/notification_provider.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 11: Track Request Screen
class TrackRequestScreen extends StatelessWidget {
  const TrackRequestScreen({super.key, required this.requestId});

  final String requestId;

  static const List<String> _timelineSteps = [
    'Pending',
    'Under Review',
    'Approved',
    'Rider Assigned',
    'Rider Accepted',
    'In Progress',
    'Completed',
  ];

  Future<void> _confirmCancel(
    BuildContext context,
    RequestModel request,
  ) async {
    final reasonController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Request?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to cancel request ${request.id}?',
              style: const TextStyle(fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'Reason for cancellation (optional)',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Request'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel Request'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;
    final reason = reasonController.text.trim().isNotEmpty
        ? reasonController.text.trim()
        : 'Cancelled by customer.';

    await context.read<RequestProvider>().cancelRequest(request.id, reason);
    if (!context.mounted) return;
    context.read<NotificationProvider>().addLocalNotification(
          title: 'Request Cancelled',
          message: 'Request ${request.id} has been cancelled.',
          category: NotificationCategory.rejected,
          requestId: request.id,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request cancelled successfully.')),
    );
  }

  void _showContactDialog(
    BuildContext context, {
    required String title,
    required String detail,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(detail),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requestProvider = context.watch<RequestProvider>();
    final request = requestProvider.getById(requestId);

    if (request == null) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Track Request'),
        body: Center(child: Text('Request not found.')),
      );
    }

    final rider = requestProvider.getRiderForRequest(request);
    final activeStep = request.status.timelineStepIndex;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Track Request',
        subtitle: request.id,
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header summary card
              Container(
                padding: const EdgeInsets.all(16),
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
                          request.id,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                        const Spacer(),
                        StatusBadge(status: request.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      request.serviceName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Scheduled: ${DateFormat('MMM d, y').format(request.scheduledDate)} • ${request.scheduledTimeSlot}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Estimated Cost: ${AppStrings.currencySymbol}${request.totalEstimatedAmount.toStringAsFixed(2)} (${request.paymentMethod.label})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const Divider(height: 22),
                    _AddressLine(
                      icon: Icons.my_location_rounded,
                      color: AppColors.primaryPurple,
                      label: 'Pickup / Store',
                      address: request.pickupAddress,
                    ),
                    const SizedBox(height: 8),
                    _AddressLine(
                      icon: Icons.location_on_rounded,
                      color: AppColors.accentOrange,
                      label: 'Destination',
                      address: request.destinationAddress,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Interactive Leaflet / OpenStreetMap Tracking Preview
              PasabayMapWidget(
                height: 185,
                pickupLabel: request.pickupAddress,
                destinationLabel: request.destinationAddress,
              ),
              const SizedBox(height: 16),

              // Assigned Rider Card (only when rider is assigned)
              if (rider != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.lightPurpleTint,
                        child: Text(
                          rider.name[0],
                          style: const TextStyle(
                            fontSize: 20,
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
                              rider.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${rider.vehicleType} • ★ ${rider.rating.toStringAsFixed(1)}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            AppRouter.riderInfo,
                            arguments: {
                              'riderId': rider.id,
                              'assignedTask':
                                  '${request.serviceName} (${request.id})',
                            },
                          );
                        },
                        child: const Text('View Rider'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Status Timeline
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Timeline',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (request.status == RequestStatus.cancelled)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lightErrorTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.cancel_rounded,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Request Cancelled${request.cancellationReason != null ? ': ${request.cancellationReason}' : ''}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...List.generate(_timelineSteps.length, (index) {
                        final isCompleted = index <= activeStep;
                        final isCurrent = index == activeStep;
                        final isLast = index == _timelineSteps.length - 1;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? AppColors.primaryPurple
                                        : AppColors.lightBackground,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isCompleted
                                          ? AppColors.primaryPurple
                                          : AppColors.border,
                                      width: 2,
                                    ),
                                  ),
                                  child: isCompleted
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                if (!isLast)
                                  Container(
                                    width: 2,
                                    height: 24,
                                    color: index < activeStep
                                        ? AppColors.primaryPurple
                                        : AppColors.border,
                                  ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                _timelineSteps[index],
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: isCurrent
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isCompleted
                                      ? AppColors.primaryText
                                      : AppColors.secondaryText,
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Action Buttons
              if (rider != null) ...[
                CustomButton(
                  label: 'Contact Rider (${rider.contactNumber})',
                  icon: Icons.call_rounded,
                  onPressed: () => _showContactDialog(
                    context,
                    title: 'Contact Rider',
                    detail:
                        'Call or message ${rider.name} at ${rider.contactNumber}.',
                  ),
                ),
                const SizedBox(height: 10),
              ],
              CustomButton(
                label: 'Contact Administrator',
                variant: CustomButtonVariant.outline,
                icon: Icons.support_agent_rounded,
                onPressed: () => _showContactDialog(
                  context,
                  title: 'PASABAYGO Admin Support',
                  detail:
                      'Support Hotline: (02) 8555-0199\nEmail: support@pasabaygo.local',
                ),
              ),
              if (request.status.canCancel) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => _confirmCancel(context, request),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                  child: const Text('Cancel Request'),
                ),
              ],
              if (request.status == RequestStatus.completed &&
                  !request.hasReview) ...[
                const SizedBox(height: 10),
                CustomButton(
                  label: 'Rate & Review Rider',
                  variant: CustomButtonVariant.accent,
                  icon: Icons.star_rounded,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.rateReview,
                      arguments: request.id,
                    );
                  },
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressLine extends StatelessWidget {
  const _AddressLine({
    required this.icon,
    required this.color,
    required this.label,
    required this.address,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.secondaryText,
                ),
              ),
              Text(
                address,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
