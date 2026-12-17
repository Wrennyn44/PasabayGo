import 'package:flutter/foundation.dart';
import '../models/earnings_model.dart';
import '../models/task_model.dart';
import '../services/earnings_service.dart';

/// Manages read-only rider earnings summary and payout history.
class RiderEarningsProvider extends ChangeNotifier {
  RiderEarningsProvider({required this._earningsService});

  final EarningsService _earningsService;

  EarningsSummaryModel _summary = const EarningsSummaryModel(
    todayEarnings: 0,
    weeklyEarnings: 0,
    monthlyEarnings: 0,
    totalCompletedTasks: 0,
    pendingPayments: 0,
    paidEarnings: 0,
  );
  List<EarningsHistoryItem> _history = [];
  bool _isLoading = false;

  EarningsSummaryModel get summary => _summary;
  List<EarningsHistoryItem> get history => List.unmodifiable(_history);
  bool get isLoading => _isLoading;

  Future<void> loadEarnings(List<RiderTaskModel> riderTasks) async {
    _isLoading = true;
    notifyListeners();
    final result = await _earningsService.fetchEarnings(riderTasks);
    _summary = result.summary;
    _history = result.history;
    _isLoading = false;
    notifyListeners();
  }
}
