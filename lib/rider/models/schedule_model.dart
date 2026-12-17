import 'task_model.dart';

/// Represents a scheduled assignment entry for the Rider Schedule screen.
class RiderScheduleItem {
  const RiderScheduleItem({
    required this.task,
    required this.date,
    required this.timeSlot,
  });

  final RiderTaskModel task;
  final DateTime date;
  final String timeSlot;

  bool get isCompleted => task.status == RiderTaskStatus.completed;
}
