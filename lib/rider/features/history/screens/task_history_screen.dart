import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/routing/rider_router.dart';
import 'package:pasabaygo/rider/widgets/rider_task_status_badge.dart';

/// RIDER SCREEN 13: Task History Screen
class TaskHistoryScreen extends StatefulWidget {
  const TaskHistoryScreen({super.key});

  @override
  State<TaskHistoryScreen> createState() => _TaskHistoryScreenState();
}

class _TaskHistoryScreenState extends State<TaskHistoryScreen> {
  static const List<String> _filters = [
    'All',
    'Completed',
    'Cancelled',
    'Declined',
  ];

  String _activeFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final tasks =
        context.watch<RiderTaskProvider>().getHistoryFiltered(_activeFilter);

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Task History',
        subtitle: 'Past completed, cancelled, and declined tasks',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: Column(
          children: [
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filters.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final f = _filters[index];
                    final selected = _activeFilter == f;
                    return ChoiceChip(
                      label: Text(f),
                      selected: selected,
                      onSelected: (_) => setState(() => _activeFilter = f),
                      selectedColor: AppColors.primaryPurple,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.primaryText,
                      ),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: tasks.isEmpty
                  ? Center(
                      child: Text(
                        'No $_activeFilter tasks in history.',
                        style: const TextStyle(color: AppColors.secondaryText),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: tasks.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return InkWell(
                          onTap: () => Navigator.of(context).pushNamed(
                            RiderRouter.taskDetails,
                            arguments: task.requestId,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(14),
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
                                      task.requestId,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryPurple,
                                      ),
                                    ),
                                    const Spacer(),
                                    RiderTaskStatusBadge(status: task.status),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${task.serviceName} • ${task.customerName}',
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      DateFormat('MMM d, y').format(
                                        task.completedAt ?? task.scheduledDate,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.secondaryText,
                                      ),
                                    ),
                                    Text(
                                      '${AppStrings.currencySymbol}${task.riderEarnings.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
