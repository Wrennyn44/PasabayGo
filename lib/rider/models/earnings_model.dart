enum EarningsPaymentStatus {
  paid('Paid'),
  pending('Pending');

  const EarningsPaymentStatus(this.label);
  final String label;
}

/// Summary metrics returned by `/api/riders/earnings/`.
class EarningsSummaryModel {
  const EarningsSummaryModel({
    required this.todayEarnings,
    required this.weeklyEarnings,
    required this.monthlyEarnings,
    required this.totalCompletedTasks,
    required this.pendingPayments,
    required this.paidEarnings,
  });

  final double todayEarnings;
  final double weeklyEarnings;
  final double monthlyEarnings;
  final int totalCompletedTasks;
  final double pendingPayments;
  final double paidEarnings;
}

/// Individual completed task payout entry returned by `/api/riders/earnings/history/`.
class EarningsHistoryItem {
  const EarningsHistoryItem({
    required this.requestId,
    required this.serviceCategory,
    required this.completionDate,
    required this.riderEarnings,
    required this.paymentStatus,
  });

  final String requestId;
  final String serviceCategory;
  final DateTime completionDate;
  final double riderEarnings;
  final EarningsPaymentStatus paymentStatus;
}
