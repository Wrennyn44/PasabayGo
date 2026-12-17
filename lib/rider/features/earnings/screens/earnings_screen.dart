import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/models/earnings_model.dart';
import 'package:pasabaygo/rider/providers/rider_earnings_provider.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';

/// RIDER SCREEN 12: Earnings Screen
///
/// Displays administrator-calculated rider earnings (read-only).
class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tasks = context.read<RiderTaskProvider>().tasks;
      context.read<RiderEarningsProvider>().loadEarnings(tasks);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiderEarningsProvider>();
    final summary = provider.summary;
    final history = provider.history;

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Earnings',
        subtitle: 'Verified rider payouts & history',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.7,
              children: [
                _MetricCard(
                  label: "Today's Earnings",
                  value:
                      '${AppStrings.currencySymbol}${summary.todayEarnings.toStringAsFixed(2)}',
                  color: AppColors.primaryPurple,
                ),
                _MetricCard(
                  label: 'Weekly Earnings',
                  value:
                      '${AppStrings.currencySymbol}${summary.weeklyEarnings.toStringAsFixed(2)}',
                  color: AppColors.secondaryPurple,
                ),
                _MetricCard(
                  label: 'Monthly Earnings',
                  value:
                      '${AppStrings.currencySymbol}${summary.monthlyEarnings.toStringAsFixed(2)}',
                  color: AppColors.accentOrange,
                ),
                _MetricCard(
                  label: 'Completed Tasks',
                  value: '${summary.totalCompletedTasks}',
                  color: AppColors.success,
                ),
                _MetricCard(
                  label: 'Pending Payments',
                  value:
                      '${AppStrings.currencySymbol}${summary.pendingPayments.toStringAsFixed(2)}',
                  color: AppColors.warning,
                ),
                _MetricCard(
                  label: 'Paid Earnings',
                  value:
                      '${AppStrings.currencySymbol}${summary.paidEarnings.toStringAsFixed(2)}',
                  color: AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Earnings History',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 10),
            if (history.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No completed task earnings recorded yet.',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                ),
              )
            else
              ...history.map((item) => _EarningsHistoryTile(item: item)),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryText,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EarningsHistoryTile extends StatelessWidget {
  const _EarningsHistoryTile({required this.item});

  final EarningsHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final isPaid = item.paymentStatus == EarningsPaymentStatus.paid;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.serviceCategory} • ${item.requestId}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  DateFormat('MMM d, y').format(item.completionDate),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${AppStrings.currencySymbol}${item.riderEarnings.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isPaid
                      ? AppColors.lightSuccessTint
                      : AppColors.lightWarningTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.paymentStatus.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isPaid ? AppColors.success : AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
