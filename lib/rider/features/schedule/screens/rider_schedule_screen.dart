import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/models/schedule_model.dart';
import 'package:pasabaygo/rider/providers/rider_schedule_provider.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/routing/rider_router.dart';
import 'package:pasabaygo/rider/widgets/rider_task_status_badge.dart';

/// RIDER SCREEN 11: Rider Schedule Screen
class RiderScheduleScreen extends StatefulWidget {
  const RiderScheduleScreen({super.key});

  @override
  State<RiderScheduleScreen> createState() => _RiderScheduleScreenState();
}

class _RiderScheduleScreenState extends State<RiderScheduleScreen> {
  bool _weeklyView = false;
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<RiderTaskProvider>().tasks;
    final scheduleProvider = context.watch<RiderScheduleProvider>();

    final items = _weeklyView
        ? scheduleProvider.buildWeeklySchedule(tasks)
        : scheduleProvider.buildDailySchedule(tasks, _selectedDay);

    final upcoming = items.where((i) => !i.isCompleted).toList();
    final completed = items.where((i) => i.isCompleted).toList();

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Rider Schedule',
        subtitle: 'Daily & weekly assigned schedule',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: Column(
          children: [
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Daily Schedule')),
                          selected: !_weeklyView,
                          onSelected: (_) =>
                              setState(() => _weeklyView = false),
                          selectedColor: AppColors.primaryPurple,
                          labelStyle: TextStyle(
                            color: !_weeklyView
                                ? Colors.white
                                : AppColors.primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Weekly Schedule')),
                          selected: _weeklyView,
                          onSelected: (_) => setState(() => _weeklyView = true),
                          selectedColor: AppColors.primaryPurple,
                          labelStyle: TextStyle(
                            color: _weeklyView
                                ? Colors.white
                                : AppColors.primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!_weeklyView) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: () => setState(
                            () => _selectedDay = _selectedDay.subtract(
                              const Duration(days: 1),
                            ),
                          ),
                        ),
                        Text(
                          DateFormat('EEEE, MMM d, y').format(_selectedDay),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryText,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: () => setState(
                            () => _selectedDay = _selectedDay.add(
                              const Duration(days: 1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Text(
                        'No scheduled assignments for this period.',
                        style: TextStyle(color: AppColors.secondaryText),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        if (upcoming.isNotEmpty) ...[
                          const Text(
                            'Upcoming Assignments',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...upcoming.map((i) => _ScheduleTile(item: i)),
                          const SizedBox(height: 16),
                        ],
                        if (completed.isNotEmpty) ...[
                          const Text(
                            'Completed Assignments',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...completed.map((i) => _ScheduleTile(item: i)),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({required this.item});

  final RiderScheduleItem item;

  @override
  Widget build(BuildContext context) {
    final task = item.task;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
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
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.lightPurpleTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.schedule_rounded,
                  color: AppColors.primaryPurple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${task.serviceName} (${task.requestId})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${DateFormat('MMM d, y').format(item.date)} • ${item.timeSlot}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              RiderTaskStatusBadge(status: task.status),
            ],
          ),
        ),
      ),
    );
  }
}
