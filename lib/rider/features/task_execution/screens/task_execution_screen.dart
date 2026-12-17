import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/image_upload_card.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/models/notification_model.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/rider/models/task_model.dart';
import 'package:pasabaygo/rider/providers/rider_auth_provider.dart';
import 'package:pasabaygo/rider/providers/rider_earnings_provider.dart';
import 'package:pasabaygo/rider/providers/rider_notification_provider.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/routing/rider_router.dart';
import 'package:pasabaygo/rider/widgets/rider_task_status_badge.dart';

/// RIDER SCREEN 07: Delivery and Errand Execution Screen
///
/// Adapts workflow steps conditionally for Local Delivery vs Errand Service.
class TaskExecutionScreen extends StatefulWidget {
  const TaskExecutionScreen({super.key, required this.requestId});

  final String requestId;

  @override
  State<TaskExecutionScreen> createState() => _TaskExecutionScreenState();
}

class _TaskExecutionScreenState extends State<TaskExecutionScreen> {
  String? _pickupProofPath;
  String? _receiptProofPath;
  String? _completionProofPath;

  ({RiderTaskStatus nextStatus, String actionLabel})? _nextActionFor(
    RiderTaskModel task,
  ) {
    final isDelivery = task.type == RequestType.localDelivery;

    switch (task.status) {
      case RiderTaskStatus.accepted:
        return (
          nextStatus: RiderTaskStatus.arrivedAtPickup,
          actionLabel: isDelivery
              ? 'Mark Arrived at Pickup'
              : 'Mark Arrived at Store',
        );
      case RiderTaskStatus.arrivedAtPickup:
        return isDelivery
            ? (
                nextStatus: RiderTaskStatus.pickedUp,
                actionLabel: 'Confirm Item Pickup',
              )
            : (
                nextStatus: RiderTaskStatus.inProgress,
                actionLabel: 'Perform Requested Errand',
              );
      case RiderTaskStatus.pickedUp:
        return (
          nextStatus: RiderTaskStatus.inProgress,
          actionLabel: isDelivery ? 'Start Delivery' : 'Proceed to Destination',
        );
      case RiderTaskStatus.inProgress:
        return (
          nextStatus: RiderTaskStatus.outForDelivery,
          actionLabel: isDelivery
              ? 'Out for Delivery'
              : 'Proceed to Customer Destination',
        );
      case RiderTaskStatus.outForDelivery:
        return (
          nextStatus: RiderTaskStatus.arrivedAtDestination,
          actionLabel: 'Arrived at Destination',
        );
      case RiderTaskStatus.arrivedAtDestination:
        return (
          nextStatus: RiderTaskStatus.completed,
          actionLabel: isDelivery
              ? 'Confirm Successful Delivery'
              : 'Mark Errand as Completed',
        );
      default:
        return null;
    }
  }

  Future<void> _advanceTask(
    RiderTaskModel task,
    RiderTaskStatus nextStatus,
  ) async {
    final riderId = context.read<RiderAuthProvider>().currentRider?.id;
    if (riderId == null) return;

    final taskProvider = context.read<RiderTaskProvider>();
    final updated = await taskProvider.updateTaskStatus(
      requestId: task.requestId,
      authenticatedRiderId: riderId,
      nextStatus: nextStatus,
      pickupProofPath: _pickupProofPath,
      receiptProofPath: _receiptProofPath,
      completionProofPath: _completionProofPath,
    );

    if (!mounted) return;
    if (updated == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            taskProvider.errorMessage ?? 'Could not update task status.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (nextStatus == RiderTaskStatus.completed) {
      await context.read<RiderEarningsProvider>().loadEarnings(
            taskProvider.tasks,
          );
      if (!mounted) return;
      context.read<RiderNotificationProvider>().addLocalNotification(
            title: 'Task Completed',
            message:
                'Completed ${task.serviceName} (${task.requestId}). Earnings recorded.',
            category: NotificationCategory.completed,
            requestId: task.requestId,
          );
      Navigator.of(context).pushReplacementNamed(
        RiderRouter.deliveryCompletion,
        arguments: task.requestId,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to ${updated.status.label}.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _reportFailedTask(RiderTaskModel task) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Unable to Complete'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Provide reason (e.g., customer unreachable, store closed)',
            ),
            validator: (v) => (v == null || v.trim().length < 4)
                ? 'Please enter a reason.'
                : null,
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
            child: const Text('Submit Report'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final riderId = context.read<RiderAuthProvider>().currentRider?.id;
    if (riderId == null) return;

    final updated = await context.read<RiderTaskProvider>().updateTaskStatus(
          requestId: task.requestId,
          authenticatedRiderId: riderId,
          nextStatus: RiderTaskStatus.failed,
          failureReason: reasonController.text,
        );
    if (!mounted) return;
    if (updated != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task reported as Unable to Complete.'),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<RiderTaskProvider>();
    final task = taskProvider.getById(widget.requestId);

    if (task == null) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Task Execution'),
        body: Center(child: Text('Task not found.')),
      );
    }

    final isDelivery = task.type == RequestType.localDelivery;
    final nextAction = _nextActionFor(task);

    final steps = isDelivery
        ? [
            'Proceed to Pickup Location',
            'Arrived at Pickup',
            'Confirm Item Pickup',
            'Start Delivery & Out for Delivery',
            'Arrived at Destination',
            'Upload Proof & Complete Delivery',
          ]
        : [
            'View Errand Instructions',
            'Arrived at Store / Establishment',
            'Perform Requested Errand & Upload Receipt',
            'Proceed to Customer Destination',
            'Arrived at Destination',
            'Upload Proof & Complete Errand',
          ];

    return Scaffold(
      appBar: CustomAppBar(
        title: isDelivery ? 'Delivery Execution' : 'Errand Execution',
        subtitle: task.requestId,
        actions: [
          IconButton(
            tooltip: 'Open Route Map',
            icon: const Icon(Icons.map_outlined, color: AppColors.primaryPurple),
            onPressed: () => Navigator.of(context).pushNamed(
              RiderRouter.mapRoute,
              arguments: task.requestId,
            ),
          ),
          IconButton(
            tooltip: 'Contact Customer',
            icon: const Icon(Icons.call_outlined, color: AppColors.primaryPurple),
            onPressed: () => Navigator.of(context).pushNamed(
              RiderRouter.customerContact,
              arguments: task.requestId,
            ),
          ),
        ],
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Task Header Card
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
                          task.serviceName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const Spacer(),
                        RiderTaskStatusBadge(status: task.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isDelivery
                          ? 'Pickup: ${task.pickupAddress}\nDestination: ${task.destinationAddress}'
                          : 'Store: ${task.storeName ?? task.pickupAddress}\nDeliver to: ${task.destinationAddress}',
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    if (!isDelivery && task.itemsList != null) ...[
                      const Divider(height: 18),
                      const Text(
                        'Errand Instructions / Items:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.itemsList!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Step checklist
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
                    Text(
                      isDelivery ? 'Delivery Workflow' : 'Errand Workflow',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(steps.length, (i) {
                      final activeIndex = switch (task.status) {
                        RiderTaskStatus.accepted => 0,
                        RiderTaskStatus.arrivedAtPickup => 1,
                        RiderTaskStatus.pickedUp => 2,
                        RiderTaskStatus.inProgress => 2,
                        RiderTaskStatus.outForDelivery => 3,
                        RiderTaskStatus.arrivedAtDestination => 4,
                        RiderTaskStatus.completed => 5,
                        _ => 0,
                      };
                      final done = i <= activeIndex;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              done
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 20,
                              color: done
                                  ? AppColors.primaryPurple
                                  : AppColors.secondaryText,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                steps[i],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight:
                                      done ? FontWeight.w700 : FontWeight.w500,
                                  color: done
                                      ? AppColors.primaryText
                                      : AppColors.secondaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Conditional Photo Uploads
              if (isDelivery &&
                  (task.status == RiderTaskStatus.arrivedAtPickup ||
                      task.status == RiderTaskStatus.pickedUp)) ...[
                ImageUploadCard(
                  title: 'Pickup Photo (Optional)',
                  subtitle: 'Capture parcel condition at pickup.',
                  imagePath: _pickupProofPath ?? task.pickupProofPath,
                  onImageSelected: (p) => setState(() => _pickupProofPath = p),
                ),
                const SizedBox(height: 12),
              ],

              if (!isDelivery &&
                  (task.status == RiderTaskStatus.arrivedAtPickup ||
                      task.status == RiderTaskStatus.inProgress)) ...[
                ImageUploadCard(
                  title: 'Receipt / Proof of Purchase',
                  subtitle:
                      'Upload official receipt for customer expense verification.',
                  imagePath: _receiptProofPath ?? task.receiptProofPath,
                  onImageSelected: (p) => setState(() => _receiptProofPath = p),
                ),
                const SizedBox(height: 12),
              ],

              if (task.status == RiderTaskStatus.arrivedAtDestination) ...[
                ImageUploadCard(
                  title: isDelivery
                      ? 'Proof of Delivery (Required)'
                      : 'Proof of Completion (Required)',
                  subtitle:
                      'Upload a photo confirming handover to the customer/recipient.',
                  imagePath: _completionProofPath ?? task.completionProofPath,
                  onImageSelected: (p) =>
                      setState(() => _completionProofPath = p),
                ),
                const SizedBox(height: 16),
              ],

              if (nextAction != null) ...[
                CustomButton(
                  label: nextAction.actionLabel,
                  variant: CustomButtonVariant.accent,
                  isLoading: taskProvider.isUpdating,
                  onPressed: () => _advanceTask(task, nextAction.nextStatus),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => _reportFailedTask(task),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: const Text('Report Unable to Complete'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
