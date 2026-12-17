import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

/// Manages tasks assigned exclusively to the authenticated rider.
class RiderTaskProvider extends ChangeNotifier {
  RiderTaskProvider({required this._taskService});

  final TaskService _taskService;

  final List<RiderTaskModel> _tasks = [];
  bool _isLoading = false;
  bool _isUpdating = false;
  String? _errorMessage;

  List<RiderTaskModel> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;
  String? get errorMessage => _errorMessage;

  int get todayAssignedCount {
    final now = DateTime.now();
    return _tasks
        .where(
          (t) =>
              t.scheduledDate.year == now.year &&
              t.scheduledDate.month == now.month &&
              t.scheduledDate.day == now.day &&
              !t.status.isTerminal,
        )
        .length;
  }

  int get pendingTasksCount =>
      _tasks.where((t) => t.status == RiderTaskStatus.assigned).length;

  int get completedTasksCount =>
      _tasks.where((t) => t.status == RiderTaskStatus.completed).length;

  double get todayEarnings {
    final now = DateTime.now();
    return _tasks
        .where(
          (t) =>
              t.status == RiderTaskStatus.completed &&
              t.completedAt != null &&
              t.completedAt!.year == now.year &&
              t.completedAt!.month == now.month &&
              t.completedAt!.day == now.day,
        )
        .fold(0.0, (sum, t) => sum + t.riderEarnings);
  }

  RiderTaskModel? get currentAssignment {
    for (final t in _tasks) {
      if (t.status.isOngoing || t.status.isNewAssignment) return t;
    }
    return null;
  }

  RiderTaskModel? getById(String requestId) {
    for (final t in _tasks) {
      if (t.requestId == requestId) return t;
    }
    return null;
  }

  List<RiderTaskModel> getAssignedFiltered(String filter) {
    switch (filter) {
      case 'New Assignments':
        return _tasks
            .where((t) => t.status == RiderTaskStatus.assigned)
            .toList();
      case 'Accepted':
        return _tasks
            .where((t) => t.status == RiderTaskStatus.accepted)
            .toList();
      case 'Ongoing':
        return _tasks
            .where(
              (t) =>
                  t.status.isOngoing &&
                  t.status != RiderTaskStatus.accepted,
            )
            .toList();
      case 'Completed':
        return _tasks
            .where((t) => t.status == RiderTaskStatus.completed)
            .toList();
      default:
        return _tasks
            .where(
              (t) =>
                  t.status != RiderTaskStatus.declined &&
                  t.status != RiderTaskStatus.cancelled &&
                  t.status != RiderTaskStatus.failed,
            )
            .toList();
    }
  }

  List<RiderTaskModel> getHistoryFiltered(String filter) {
    final history = _tasks.where((t) => t.status.isTerminal).toList();
    switch (filter) {
      case 'Completed':
        return history
            .where((t) => t.status == RiderTaskStatus.completed)
            .toList();
      case 'Cancelled':
        return history
            .where(
              (t) =>
                  t.status == RiderTaskStatus.cancelled ||
                  t.status == RiderTaskStatus.failed,
            )
            .toList();
      case 'Declined':
        return history
            .where((t) => t.status == RiderTaskStatus.declined)
            .toList();
      default:
        return history;
    }
  }

  Future<void> loadTasks(String authenticatedRiderId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final fetched = await _taskService.fetchAssignedTasks(
        authenticatedRiderId,
      );
      _tasks
        ..clear()
        ..addAll(fetched);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<RiderTaskModel?> acceptTask({
    required String requestId,
    required String authenticatedRiderId,
  }) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _taskService.acceptTask(
        requestId: requestId,
        authenticatedRiderId: authenticatedRiderId,
      );
      _replaceTask(updated);
      return updated;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  Future<RiderTaskModel?> declineTask({
    required String requestId,
    required String authenticatedRiderId,
    required String reason,
  }) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _taskService.declineTask(
        requestId: requestId,
        authenticatedRiderId: authenticatedRiderId,
        reason: reason,
      );
      _replaceTask(updated);
      return updated;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  Future<RiderTaskModel?> updateTaskStatus({
    required String requestId,
    required String authenticatedRiderId,
    required RiderTaskStatus nextStatus,
    String? pickupProofPath,
    String? receiptProofPath,
    String? completionProofPath,
    String? failureReason,
  }) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _taskService.updateTaskStatus(
        requestId: requestId,
        authenticatedRiderId: authenticatedRiderId,
        nextStatus: nextStatus,
        pickupProofPath: pickupProofPath,
        receiptProofPath: receiptProofPath,
        completionProofPath: completionProofPath,
        failureReason: failureReason,
      );
      _replaceTask(updated);
      return updated;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  void _replaceTask(RiderTaskModel updated) {
    final idx = _tasks.indexWhere((t) => t.requestId == updated.requestId);
    if (idx != -1) {
      _tasks[idx] = updated;
    }
  }
}
