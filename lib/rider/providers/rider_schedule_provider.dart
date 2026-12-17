import 'package:flutter/foundation.dart';
import '../models/schedule_model.dart';
import '../models/task_model.dart';

/// Builds daily and weekly rider schedules from assigned tasks.
class RiderScheduleProvider extends ChangeNotifier {
  List<RiderScheduleItem> buildDailySchedule(
    List<RiderTaskModel> tasks,
    DateTime day,
  ) {
    return tasks
        .where(
          (t) =>
              t.status != RiderTaskStatus.declined &&
              t.status != RiderTaskStatus.cancelled &&
              t.scheduledDate.year == day.year &&
              t.scheduledDate.month == day.month &&
              t.scheduledDate.day == day.day,
        )
        .map(
          (t) => RiderScheduleItem(
            task: t,
            date: t.scheduledDate,
            timeSlot: t.scheduledTimeSlot,
          ),
        )
        .toList();
  }

  List<RiderScheduleItem> buildWeeklySchedule(List<RiderTaskModel> tasks) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekEnd = today.add(const Duration(days: 7));

    return tasks
        .where(
          (t) =>
              t.status != RiderTaskStatus.declined &&
              t.status != RiderTaskStatus.cancelled &&
              !t.scheduledDate.isBefore(today.subtract(const Duration(days: 1))) &&
              t.scheduledDate.isBefore(weekEnd),
        )
        .map(
          (t) => RiderScheduleItem(
            task: t,
            date: t.scheduledDate,
            timeSlot: t.scheduledTimeSlot,
          ),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }
}
