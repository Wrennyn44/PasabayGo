import '../../core/constants/app_strings.dart';
import '../../services/api_client.dart';
import '../models/earnings_model.dart';
import '../models/task_model.dart';

/// Computes/fetches administrator-approved rider earnings from completed tasks.
class EarningsService {
  EarningsService({required this._apiClient});

  final ApiClient _apiClient;

  Future<({EarningsSummaryModel summary, List<EarningsHistoryItem> history})>
      fetchEarnings(List<RiderTaskModel> riderTasks) async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.get(AppStrings.endpointRiderEarnings);
      await _apiClient.get(AppStrings.endpointRiderEarningsHistory);
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final now = DateTime.now();
    final completed = riderTasks
        .where((t) => t.status == RiderTaskStatus.completed)
        .toList();

    double today = 0;
    double weekly = 0;
    double monthly = 0;
    double pending = 0;
    double paid = 0;

    final history = <EarningsHistoryItem>[];

    for (final task in completed) {
      final date = task.completedAt ?? task.scheduledDate;
      final isToday = date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
      final isThisWeek = now.difference(date).inDays <= 7;
      final isThisMonth = date.year == now.year && date.month == now.month;

      if (isToday) today += task.riderEarnings;
      if (isThisWeek) weekly += task.riderEarnings;
      if (isThisMonth) monthly += task.riderEarnings;

      // Tasks completed today are Pending payout; older completed tasks are Paid
      final paymentStatus = isToday
          ? EarningsPaymentStatus.pending
          : EarningsPaymentStatus.paid;

      if (paymentStatus == EarningsPaymentStatus.pending) {
        pending += task.riderEarnings;
      } else {
        paid += task.riderEarnings;
      }

      history.add(
        EarningsHistoryItem(
          requestId: task.requestId,
          serviceCategory: task.serviceName,
          completionDate: date,
          riderEarnings: task.riderEarnings,
          paymentStatus: paymentStatus,
        ),
      );
    }

    return (
      summary: EarningsSummaryModel(
        todayEarnings: today,
        weeklyEarnings: weekly,
        monthlyEarnings: monthly,
        totalCompletedTasks: completed.length,
        pendingPayments: pending,
        paidEarnings: paid,
      ),
      history: history,
    );
  }
}
