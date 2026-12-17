enum NotificationCategory {
  submitted,
  approved,
  rejected,
  riderAssigned,
  riderAccepted,
  started,
  completed,
  scheduleChanged,
  paymentUpdate,
}

/// Customer notification item aligned with `/api/notifications/`.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.createdAt,
    this.isRead = false,
    this.requestId,
  });

  final String id;
  final String title;
  final String message;
  final NotificationCategory category;
  final DateTime createdAt;
  final bool isRead;
  final String? requestId;

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      message: message,
      category: category,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      requestId: requestId,
    );
  }
}
