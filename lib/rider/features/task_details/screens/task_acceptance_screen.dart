import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/routing/rider_router.dart';
import 'package:pasabaygo/rider/widgets/rider_task_status_badge.dart';

/// RIDER SCREEN 06: Task Acceptance Screen
class TaskAcceptanceScreen extends StatelessWidget {
  const TaskAcceptanceScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final task = context.watch<RiderTaskProvider>().getById(requestId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          maxWidth: 540,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    color: AppColors.lightSuccessTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 54,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Task Accepted!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'The Customer Application and Administrator Dashboard have been updated with your acceptance.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 22),
                if (task != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.lightBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _Row('Reference Number', task.requestId),
                        _Row('Customer', task.customerName),
                        _Row('Phone', task.customerPhone),
                        _Row('Pickup', task.pickupAddress),
                        _Row('Destination', task.destinationAddress),
                        _Row(
                          'Schedule',
                          '${DateFormat('MMM d, y').format(task.scheduledDate)} • ${task.scheduledTimeSlot}',
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Task Status',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.secondaryText,
                              ),
                            ),
                            RiderTaskStatusBadge(status: task.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Start Task Execution',
                  variant: CustomButtonVariant.accent,
                  icon: Icons.play_arrow_rounded,
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(
                      RiderRouter.taskExecution,
                      arguments: requestId,
                    );
                  },
                ),
                const SizedBox(height: 10),
                CustomButton(
                  label: 'Back to Dashboard',
                  variant: CustomButtonVariant.outline,
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      RiderRouter.dashboard,
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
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
