import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/admin/models/admin_models.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 10: Payment Management
class PaymentManagementScreen extends StatelessWidget {
  const PaymentManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final adminName =
        context.watch<AdminAuthProvider>().currentAdmin?.fullName ?? 'Admin';
    final payments = dash.payments;

    final completedCount = payments
        .where((p) => p.status == AdminPaymentStatus.completed)
        .length;
    final pendingCount =
        payments.where((p) => p.status == AdminPaymentStatus.pending).length;
    final refundedCount =
        payments.where((p) => p.status == AdminPaymentStatus.refunded).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Management',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _PayMetric('Total Transactions', '${payments.length}'),
              _PayMetric(
                'Total Revenue',
                '${AppStrings.currencySymbol}${dash.totalRevenue.toStringAsFixed(2)}',
              ),
              _PayMetric('Completed', '$completedCount'),
              _PayMetric('Pending', '$pendingCount'),
              _PayMetric('Refunded', '$refundedCount'),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Transaction ID')),
                  DataColumn(label: Text('Request ID')),
                  DataColumn(label: Text('Customer')),
                  DataColumn(label: Text('Method')),
                  DataColumn(label: Text('Amount')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: payments.map((p) {
                  return DataRow(
                    cells: [
                      DataCell(Text(p.transactionId)),
                      DataCell(Text(p.requestId)),
                      DataCell(Text(p.customerName)),
                      DataCell(Text(p.method.label)),
                      DataCell(
                        Text(
                          '${AppStrings.currencySymbol}${p.amount.toStringAsFixed(2)}',
                        ),
                      ),
                      DataCell(
                        Text(DateFormat('MMM d, y').format(p.transactionDate)),
                      ),
                      DataCell(Text(p.status.label)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (p.status == AdminPaymentStatus.pending)
                              TextButton(
                                onPressed: () => dash.updatePaymentStatus(
                                  p.transactionId,
                                  AdminPaymentStatus.completed,
                                  adminName,
                                ),
                                child: const Text('Verify'),
                              ),
                            if (p.status == AdminPaymentStatus.completed)
                              TextButton(
                                onPressed: () => dash.updatePaymentStatus(
                                  p.transactionId,
                                  AdminPaymentStatus.refunded,
                                  adminName,
                                ),
                                child: const Text(
                                  'Refund',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayMetric extends StatelessWidget {
  const _PayMetric(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 175,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryPurple,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
