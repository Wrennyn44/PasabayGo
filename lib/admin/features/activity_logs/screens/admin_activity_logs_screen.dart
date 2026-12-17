import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 17: Admin Activity Logs (Immutable Audit Trail)
class AdminActivityLogsScreen extends StatelessWidget {
  const AdminActivityLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final logs = context.watch<AdminDashboardProvider>().activityLogs;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admin Activity Logs',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Read-only audit log of all administrative approvals, assignments, pricing, and account changes.',
            style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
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
                  DataColumn(label: Text('Administrator')),
                  DataColumn(label: Text('Action Performed')),
                  DataColumn(label: Text('Related Ref')),
                  DataColumn(label: Text('Previous Value')),
                  DataColumn(label: Text('Updated Value')),
                  DataColumn(label: Text('Date & Time')),
                ],
                rows: logs.map((l) {
                  return DataRow(
                    cells: [
                      DataCell(Text(l.adminName)),
                      DataCell(Text(l.action)),
                      DataCell(Text(l.targetRef)),
                      DataCell(Text(l.previousValue ?? '-')),
                      DataCell(Text(l.updatedValue ?? '-')),
                      DataCell(
                        Text(DateFormat('MMM d, y • h:mm a').format(l.timestamp)),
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
