import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/admin/models/admin_models.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 04: Rider Management
class RiderManagementScreen extends StatefulWidget {
  const RiderManagementScreen({super.key});

  @override
  State<RiderManagementScreen> createState() => _RiderManagementScreenState();
}

class _RiderManagementScreenState extends State<RiderManagementScreen> {
  String _search = '';

  void _showAddRiderDialog(BuildContext context, String adminName) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final vehicleCtrl = TextEditingController(text: 'Motorcycle');
    final plateCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add / Register Rider'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Valid email required'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Contact Number'),
                    validator: (v) =>
                        (v == null || v.trim().length < 10) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: vehicleCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Vehicle Type'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: plateCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Plate Number'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              context.read<AdminDashboardProvider>().addRider(
                    fullName: nameCtrl.text,
                    email: emailCtrl.text,
                    phoneNumber: phoneCtrl.text,
                    vehicleType: vehicleCtrl.text,
                    plateNumber: plateCtrl.text,
                    adminName: adminName,
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Register Rider'),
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

    final riders = dash.riders.where((r) {
      return _search.isEmpty ||
          r.fullName.toLowerCase().contains(_search.toLowerCase()) ||
          r.id.toLowerCase().contains(_search.toLowerCase());
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Rider Management',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddRiderDialog(context, adminName),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text('Add Rider'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  minimumSize: const Size(135, 44),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 320,
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search riders by ID or name...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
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
                  DataColumn(label: Text('Rider ID')),
                  DataColumn(label: Text('Rider Name')),
                  DataColumn(label: Text('Contact')),
                  DataColumn(label: Text('Vehicle & Plate')),
                  DataColumn(label: Text('Availability')),
                  DataColumn(label: Text('Approval')),
                  DataColumn(label: Text('Tasks / Rating')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: riders.map((r) {
                  final assignedCount = dash.requests
                      .where((req) => req.riderId == r.id)
                      .length;
                  return DataRow(
                    cells: [
                      DataCell(Text(r.id)),
                      DataCell(Text(r.fullName)),
                      DataCell(Text(r.phoneNumber)),
                      DataCell(Text('${r.vehicleType} (${r.plateNumber})')),
                      DataCell(
                        Chip(
                          label: Text(r.availability.label),
                          backgroundColor: r.availability.tintColor,
                          labelStyle: TextStyle(
                            color: r.availability.color,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      DataCell(Text(r.approvalStatus.label)),
                      DataCell(
                        Text(
                          '$assignedCount tasks • ★ ${r.rating.toStringAsFixed(1)} • ${AppStrings.currencySymbol}${r.paidEarnings.toStringAsFixed(0)}',
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (r.approvalStatus ==
                                RiderApprovalStatus.pendingVerification) ...[
                              TextButton(
                                onPressed: () => dash.updateRiderApproval(
                                  r.id,
                                  RiderApprovalStatus.approved,
                                  adminName,
                                ),
                                child: const Text(
                                  'Approve',
                                  style: TextStyle(color: AppColors.success),
                                ),
                              ),
                              TextButton(
                                onPressed: () => dash.updateRiderApproval(
                                  r.id,
                                  RiderApprovalStatus.rejected,
                                  adminName,
                                ),
                                child: const Text(
                                  'Reject',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              ),
                            ],
                            TextButton(
                              onPressed: () =>
                                  dash.toggleRiderActive(r.id, adminName),
                              child: Text(
                                r.isActive ? 'Deactivate' : 'Activate',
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
