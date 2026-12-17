import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/models/notification_model.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/rider/models/task_model.dart';
import 'package:pasabaygo/rider/providers/rider_auth_provider.dart';
import 'package:pasabaygo/rider/providers/rider_notification_provider.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/routing/rider_router.dart';
import 'package:pasabaygo/rider/widgets/rider_task_status_badge.dart';

/// RIDER SCREEN 05: Task Details Screen
class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key, required this.requestId});

  final String requestId;

  Future<void> _acceptTask(BuildContext context, RiderTaskModel task) async {
    final riderId = context.read<RiderAuthProvider>().currentRider?.id;
    if (riderId == null) return;

    final taskProvider = context.read<RiderTaskProvider>();
    final updated = await taskProvider.acceptTask(
      requestId: task.requestId,
      authenticatedRiderId: riderId,
    );

    if (!context.mounted) return;
    if (updated == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            taskProvider.errorMessage ?? 'Could not accept task.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    context.read<RiderNotificationProvider>().addLocalNotification(
          title: 'Assignment Accepted',
          message: 'You accepted ${task.serviceName} (${task.requestId}).',
          category: NotificationCategory.riderAccepted,
          requestId: task.requestId,
        );

    Navigator.of(context).pushReplacementNamed(
      RiderRouter.taskAcceptance,
      arguments: task.requestId,
    );
  }

  Future<void> _declineTask(BuildContext context, RiderTaskModel task) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Decline Assignment'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Please provide a reason for declining. The administrator will be notified to reassign this task.',
                style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'e.g. Vehicle issue, outside service area...',
                ),
                validator: (v) => (v == null || v.trim().length < 4)
                    ? 'A reason is required to decline.'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Confirm Decline'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final riderId = context.read<RiderAuthProvider>().currentRider?.id;
    if (riderId == null) return;

    final updated = await context.read<RiderTaskProvider>().declineTask(
          requestId: task.requestId,
          authenticatedRiderId: riderId,
          reason: reasonController.text,
        );

    if (!context.mounted) return;
    if (updated != null) {
      context.read<RiderNotificationProvider>().addLocalNotification(
            title: 'Assignment Declined',
            message:
                'You declined ${task.requestId}. Admin has been notified.',
            category: NotificationCategory.rejected,
            requestId: task.requestId,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task declined and administrator notified.'),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<RiderTaskProvider>();
    final task = taskProvider.getById(requestId);

    if (task == null) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Task Details'),
        body: Center(
          child: Text('Task not found or not assigned to your account.'),
        ),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Task Details',
        subtitle: task.requestId,
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status & Earnings Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.serviceName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Estimated Rider Earnings: ${AppStrings.currencySymbol}${task.riderEarnings.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                    RiderTaskStatusBadge(status: task.status),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Customer Information
              _SectionCard(
                title: 'Customer Information',
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.lightPurpleTint,
                        child: Text(
                          task.customerName.isNotEmpty
                              ? task.customerName[0]
                              : 'C',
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
                              task.customerName,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryText,
                              ),
                            ),
                            Text(
                              task.customerPhone,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            RiderRouter.customerContact,
                            arguments: task.requestId,
                          );
                        },
                        icon: const Icon(Icons.call_outlined, size: 18),
                        label: const Text('Contact'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Service Information
              _SectionCard(
                title: 'Service Information',
                children: [
                  _DetailRow('Request ID', task.requestId),
                  _DetailRow('Category', task.type.label),
                  _DetailRow('Service', task.serviceName),
                  if (task.type == RequestType.localDelivery) ...[
                    if (task.itemCategory != null)
                      _DetailRow('Item Category', task.itemCategory!),
                    if (task.itemDescription != null)
                      _DetailRow('Description', task.itemDescription!),
                    if (task.packageSize != null)
                      _DetailRow('Package Size', task.packageSize!.label),
                  ] else ...[
                    if (task.storeName != null)
                      _DetailRow('Store / Place', task.storeName!),
                    if (task.itemsList != null)
                      _DetailRow('Errand List', task.itemsList!),
                    if (task.estimatedBudget != null)
                      _DetailRow(
                        'Est. Budget',
                        '${AppStrings.currencySymbol}${task.estimatedBudget!.toStringAsFixed(2)}',
                      ),
                  ],
                  if (task.specialInstructions != null &&
                      task.specialInstructions!.isNotEmpty)
                    _DetailRow('Instructions', task.specialInstructions!),
                ],
              ),
              const SizedBox(height: 14),

              // Location Information & Map Preview
              _SectionCard(
                title: 'Location Information',
                children: [
                  _DetailRow('Pickup / Store', task.pickupAddress),
                  _DetailRow('Destination', task.destinationAddress),
                  if (task.distanceEstimateKm != null)
                    _DetailRow(
                      'Distance Estimate',
                      '~${task.distanceEstimateKm!.toStringAsFixed(1)} km',
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        RiderRouter.mapRoute,
                        arguments: task.requestId,
                      );
                    },
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('View Route & Map'),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Schedule Information
              _SectionCard(
                title: 'Schedule',
                children: [
                  _DetailRow(
                    'Requested Date',
                    DateFormat('MMM d, y').format(task.scheduledDate),
                  ),
                  _DetailRow('Preferred Time', task.scheduledTimeSlot),
                  _DetailRow(
                    'Assigned On',
                    DateFormat('MMM d, y • h:mm a').format(task.assignedAt),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Actions based on task status
              if (task.status == RiderTaskStatus.assigned) ...[
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        label: 'Decline Task',
                        variant: CustomButtonVariant.outline,
                        isLoading: taskProvider.isUpdating,
                        onPressed: () => _declineTask(context, task),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: CustomButton(
                        label: 'Accept Task',
                        variant: CustomButtonVariant.accent,
                        isLoading: taskProvider.isUpdating,
                        onPressed: () => _acceptTask(context, task),
                      ),
                    ),
                  ],
                ),
              ] else if (task.status.isOngoing) ...[
                CustomButton(
                  label: 'Proceed to Task Execution',
                  variant: CustomButtonVariant.accent,
                  icon: Icons.play_arrow_rounded,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      RiderRouter.taskExecution,
                      arguments: task.requestId,
                    );
                  },
                ),
              ] else if (task.status == RiderTaskStatus.completed) ...[
                CustomButton(
                  label: 'View Completion Summary',
                  variant: CustomButtonVariant.outline,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      RiderRouter.deliveryCompletion,
                      arguments: task.requestId,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryPurple,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
