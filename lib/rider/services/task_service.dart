import '../../core/constants/app_strings.dart';
import '../../models/notification_model.dart';
import '../../services/api_client.dart';
import '../../services/shared_mock_backend.dart';
import '../models/task_model.dart';

/// Manages assigned tasks, controlled status transitions, proof uploads, and
/// synchronization with the shared Customer/Admin backend.
class TaskService {
  TaskService({required this._apiClient});

  final ApiClient _apiClient;

  // Per-task rider metadata (proof paths, granular rider status) keyed by requestId
  final Map<String, RiderTaskStatus> _granularStatuses = {};
  final Map<String, String> _pickupProofs = {};
  final Map<String, String> _receiptProofs = {};
  final Map<String, String> _completionProofs = {};
  final Map<String, DateTime> _completedDates = {};
  final Map<String, String> _declineReasons = {};

  /// Retrieves only tasks assigned to [authenticatedRiderId].
  Future<List<RiderTaskModel>> fetchAssignedTasks(
    String authenticatedRiderId,
  ) async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.get(AppStrings.endpointRiderTasks);
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));

    return SharedMockBackend.instance.requests
        .where((req) => req.riderId == authenticatedRiderId)
        .map(
          (req) => RiderTaskModel.fromRequest(
            req,
            overrideStatus: _granularStatuses[req.id],
            pickupProofPath: _pickupProofs[req.id],
            receiptProofPath: _receiptProofs[req.id],
            completionProofPath: _completionProofs[req.id],
            completedAt: _completedDates[req.id],
            declineOrFailureReason: _declineReasons[req.id],
          ),
        )
        .toList();
  }

  /// Fetches a single task only if owned by [authenticatedRiderId].
  RiderTaskModel? getTaskById({
    required String requestId,
    required String authenticatedRiderId,
  }) {
    final req = SharedMockBackend.instance.requests
        .where((r) => r.id == requestId && r.riderId == authenticatedRiderId)
        .firstOrNull;
    if (req == null) return null;

    return RiderTaskModel.fromRequest(
      req,
      overrideStatus: _granularStatuses[req.id],
      pickupProofPath: _pickupProofs[req.id],
      receiptProofPath: _receiptProofs[req.id],
      completionProofPath: _completionProofs[req.id],
      completedAt: _completedDates[req.id],
      declineOrFailureReason: _declineReasons[req.id],
    );
  }

  void _assertOwnership(String requestId, String authenticatedRiderId) {
    final owned = SharedMockBackend.instance.requests.any(
      (r) => r.id == requestId && r.riderId == authenticatedRiderId,
    );
    if (!owned) {
      throw const ApiException(
        message: 'Unauthorized: You cannot access or modify another rider task.',
        statusCode: 403,
      );
    }
  }

  /// Accepts an assigned task after checking for schedule overlap.
  Future<RiderTaskModel> acceptTask({
    required String requestId,
    required String authenticatedRiderId,
  }) async {
    _assertOwnership(requestId, authenticatedRiderId);
    final task = getTaskById(
      requestId: requestId,
      authenticatedRiderId: authenticatedRiderId,
    )!;

    if (!task.status.canTransitionTo(
      RiderTaskStatus.accepted,
      type: task.type,
    )) {
      throw const ApiException(
        message: 'Invalid status transition: Task cannot be accepted.',
        statusCode: 400,
      );
    }

    // Check for conflicting accepted/ongoing schedule on same date & time slot
    final allMyTasks = await fetchAssignedTasks(authenticatedRiderId);
    final hasConflict = allMyTasks.any(
      (other) =>
          other.requestId != requestId &&
          other.status.isOngoing &&
          other.scheduledDate.year == task.scheduledDate.year &&
          other.scheduledDate.month == task.scheduledDate.month &&
          other.scheduledDate.day == task.scheduledDate.day &&
          other.scheduledTimeSlot == task.scheduledTimeSlot,
    );
    if (hasConflict) {
      throw const ApiException(
        message:
            'Schedule conflict: You already have an active task in this time slot.',
        statusCode: 409,
      );
    }

    if (!ApiClient.useMockBackend) {
      await _apiClient.post(
        '${AppStrings.endpointRiderTasks}$requestId/accept/',
      );
    }

    _granularStatuses[requestId] = RiderTaskStatus.accepted;
    SharedMockBackend.instance.updateRequestStatus(
      requestId: requestId,
      newStatus: RiderTaskStatus.accepted.toSharedRequestStatus(),
    );

    SharedMockBackend.instance.customerNotifications.insert(
      0,
      NotificationModel(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Rider Accepted Task',
        message:
            'Your rider has accepted your ${task.serviceName} request ($requestId).',
        category: NotificationCategory.riderAccepted,
        createdAt: DateTime.now(),
        isRead: false,
        requestId: requestId,
      ),
    );

    return task.copyWith(status: RiderTaskStatus.accepted);
  }

  /// Declines an assigned task with a mandatory reason and notifies admin.
  Future<RiderTaskModel> declineTask({
    required String requestId,
    required String authenticatedRiderId,
    required String reason,
  }) async {
    _assertOwnership(requestId, authenticatedRiderId);
    if (reason.trim().isEmpty) {
      throw const ApiException(
        message: 'Please provide a reason for declining this assignment.',
        statusCode: 400,
      );
    }

    final task = getTaskById(
      requestId: requestId,
      authenticatedRiderId: authenticatedRiderId,
    )!;

    if (!ApiClient.useMockBackend) {
      await _apiClient.post(
        '${AppStrings.endpointRiderTasks}$requestId/decline/',
        body: {'reason': reason.trim()},
      );
    }

    _granularStatuses[requestId] = RiderTaskStatus.declined;
    _declineReasons[requestId] = reason.trim();
    SharedMockBackend.instance.updateRequestStatus(
      requestId: requestId,
      newStatus: RiderTaskStatus.declined.toSharedRequestStatus(),
      cancellationReason: 'Rider declined: ${reason.trim()}',
    );

    return task.copyWith(
      status: RiderTaskStatus.declined,
      declineOrFailureReason: reason.trim(),
    );
  }

  /// Advances task progress with controlled state-machine validation.
  Future<RiderTaskModel> updateTaskStatus({
    required String requestId,
    required String authenticatedRiderId,
    required RiderTaskStatus nextStatus,
    String? pickupProofPath,
    String? receiptProofPath,
    String? completionProofPath,
    String? failureReason,
  }) async {
    _assertOwnership(requestId, authenticatedRiderId);
    final task = getTaskById(
      requestId: requestId,
      authenticatedRiderId: authenticatedRiderId,
    )!;

    if (!task.status.canTransitionTo(nextStatus, type: task.type)) {
      throw ApiException(
        message:
            'Cannot transition from ${task.status.label} to ${nextStatus.label}.',
        statusCode: 400,
      );
    }

    if (nextStatus == RiderTaskStatus.failed &&
        (failureReason == null || failureReason.trim().isEmpty)) {
      throw const ApiException(
        message: 'A reason is required when reporting an unsuccessful task.',
        statusCode: 400,
      );
    }

    if (nextStatus == RiderTaskStatus.completed) {
      final effectiveProof =
          completionProofPath ?? task.completionProofPath;
      if (effectiveProof == null || effectiveProof.isEmpty) {
        throw const ApiException(
          message: 'Please upload proof of delivery/completion first.',
          statusCode: 400,
        );
      }
    }

    if (pickupProofPath != null) _pickupProofs[requestId] = pickupProofPath;
    if (receiptProofPath != null) _receiptProofs[requestId] = receiptProofPath;
    if (completionProofPath != null) {
      _completionProofs[requestId] = completionProofPath;
    }
    if (failureReason != null) _declineReasons[requestId] = failureReason.trim();

    _granularStatuses[requestId] = nextStatus;
    if (nextStatus == RiderTaskStatus.completed) {
      _completedDates[requestId] = DateTime.now();
    }

    SharedMockBackend.instance.updateRequestStatus(
      requestId: requestId,
      newStatus: nextStatus.toSharedRequestStatus(),
      cancellationReason: failureReason?.trim(),
    );

    // Notify Customer on key milestones
    if (nextStatus == RiderTaskStatus.inProgress ||
        nextStatus == RiderTaskStatus.outForDelivery ||
        nextStatus == RiderTaskStatus.completed) {
      SharedMockBackend.instance.customerNotifications.insert(
        0,
        NotificationModel(
          id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
          title: nextStatus == RiderTaskStatus.completed
              ? 'Delivery Completed'
              : 'Task ${nextStatus.label}',
          message:
              '${task.serviceName} ($requestId) is now ${nextStatus.label}.',
          category: nextStatus == RiderTaskStatus.completed
              ? NotificationCategory.completed
              : NotificationCategory.started,
          createdAt: DateTime.now(),
          isRead: false,
          requestId: requestId,
        ),
      );
    }

    return task.copyWith(
      status: nextStatus,
      completedAt: _completedDates[requestId],
      pickupProofPath: _pickupProofs[requestId],
      receiptProofPath: _receiptProofs[requestId],
      completionProofPath: _completionProofs[requestId],
      declineOrFailureReason: _declineReasons[requestId],
    );
  }
}
