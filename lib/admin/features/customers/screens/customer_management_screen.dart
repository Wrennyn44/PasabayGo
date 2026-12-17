import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/core/widgets/status_badge.dart';
import 'package:pasabaygo/admin/models/admin_models.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 03: Customer Management
class CustomerManagementScreen extends StatefulWidget {
  const CustomerManagementScreen({super.key});

  @override
  State<CustomerManagementScreen> createState() =>
      _CustomerManagementScreenState();
}

class _CustomerManagementScreenState extends State<CustomerManagementScreen> {
  String _search = '';
  String _statusFilter = 'All';

  void _openCustomerDetails(
    BuildContext context,
    CustomerRecordModel customer,
    AdminDashboardProvider dash,
  ) {
    final history = dash.requests
        .where(
          (r) => r.customerName.toLowerCase() == customer.fullName.toLowerCase(),
        )
        .toList();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${customer.fullName} (${customer.id})'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Email: ${customer.email}'),
                Text('Phone: ${customer.phoneNumber}'),
                Text('Address: ${customer.homeAddress}'),
                Text(
                  'Registered: ${DateFormat('MMM d, y').format(customer.registeredAt)}',
                ),
                Text('Status: ${customer.isActive ? 'Active' : 'Inactive'}'),
                const Divider(height: 20),
                Text(
                  'Request History (${history.length})',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (history.isEmpty)
                  const Text('No requests submitted yet.')
                else
                  ...history.map(
                    (r) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${r.id} • ${r.serviceName}'),
                      subtitle: Text(
                        '${AppStrings.currencySymbol}${r.totalEstimatedAmount.toStringAsFixed(0)} • ${DateFormat('MMM d, y').format(r.createdAt)}',
                      ),
                      trailing: StatusBadge(status: r.status),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final adminName =
        context.watch<AdminAuthProvider>().currentAdmin?.fullName ?? 'Admin';

    final filtered = dash.customers.where((c) {
      final matchesSearch = _search.isEmpty ||
          c.fullName.toLowerCase().contains(_search.toLowerCase()) ||
          c.email.toLowerCase().contains(_search.toLowerCase()) ||
          c.id.toLowerCase().contains(_search.toLowerCase());
      final matchesStatus = _statusFilter == 'All' ||
          (_statusFilter == 'Active' && c.isActive) ||
          (_statusFilter == 'Inactive' && !c.isActive);
      return matchesSearch && matchesStatus;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer Management',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search customers by ID, name, or email...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              ...['All', 'Active', 'Inactive'].map(
                (f) => ChoiceChip(
                  label: Text(f),
                  selected: _statusFilter == f,
                  onSelected: (_) => setState(() => _statusFilter = f),
                  selectedColor: AppColors.primaryPurple,
                  labelStyle: TextStyle(
                    color: _statusFilter == f
                        ? Colors.white
                        : AppColors.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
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
                  DataColumn(label: Text('Customer ID')),
                  DataColumn(label: Text('Full Name')),
                  DataColumn(label: Text('Email')),
                  DataColumn(label: Text('Contact Number')),
                  DataColumn(label: Text('Registered')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: filtered.map((c) {
                  return DataRow(
                    cells: [
                      DataCell(Text(c.id)),
                      DataCell(Text(c.fullName)),
                      DataCell(Text(c.email)),
                      DataCell(Text(c.phoneNumber)),
                      DataCell(
                        Text(DateFormat('MMM d, y').format(c.registeredAt)),
                      ),
                      DataCell(
                        Chip(
                          label: Text(c.isActive ? 'Active' : 'Inactive'),
                          backgroundColor: c.isActive
                              ? AppColors.lightSuccessTint
                              : AppColors.lightErrorTint,
                          labelStyle: TextStyle(
                            color: c.isActive
                                ? AppColors.success
                                : AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  _openCustomerDetails(context, c, dash),
                              child: const Text('Details'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  dash.toggleCustomerStatus(c.id, adminName),
                              child: Text(
                                c.isActive ? 'Deactivate' : 'Activate',
                                style: TextStyle(
                                  color: c.isActive
                                      ? AppColors.error
                                      : AppColors.success,
                                ),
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
