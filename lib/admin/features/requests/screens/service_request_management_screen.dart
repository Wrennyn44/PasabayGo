import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/core/widgets/status_badge.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 05: Service Request Management
class ServiceRequestManagementScreen extends StatefulWidget {
  const ServiceRequestManagementScreen({super.key});

  @override
  State<ServiceRequestManagementScreen> createState() =>
      _ServiceRequestManagementScreenState();
}

class _ServiceRequestManagementScreenState
    extends State<ServiceRequestManagementScreen> {
  static const List<String> _filters = [
    'All Requests',
    'Pending',
    'Under Review',
    'Approved',
    'Assigned',
    'Ongoing',
    'Completed',
    'Cancelled',
    'Rejected',
  ];

  String _activeFilter = 'All Requests';
  String _search = '';

  List<RequestModel> _applyFilters(List<RequestModel> all) {
    return all.where((r) {
      final matchesSearch = _search.isEmpty ||
          r.id.toLowerCase().contains(_search.toLowerCase()) ||
          r.customerName.toLowerCase().contains(_search.toLowerCase()) ||
          r.serviceName.toLowerCase().contains(_search.toLowerCase());

      if (!matchesSearch) return false;

      switch (_activeFilter) {
        case 'Pending':
          return r.status == RequestStatus.pending;
        case 'Under Review':
          return r.status == RequestStatus.underReview;
        case 'Approved':
          return r.status == RequestStatus.approved;
        case 'Assigned':
          return r.status == RequestStatus.riderAssigned ||
              r.status == RequestStatus.riderAccepted;
        case 'Ongoing':
          return r.status == RequestStatus.inProgress;
        case 'Completed':
          return r.status == RequestStatus.completed;
        case 'Cancelled':
          return r.status == RequestStatus.cancelled &&
              !(r.cancellationReason?.startsWith('Rejected') ?? false);
        case 'Rejected':
          return r.status == RequestStatus.cancelled &&
              (r.cancellationReason?.startsWith('Rejected') ?? false);
        default:
          return true;
      }
    }).toList();
  }

  void _showRequestDetails(
    BuildContext context,
    RequestModel req,
    AdminDashboardProvider dash,
    String adminName,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${req.id} • ${req.serviceName}'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusBadge(status: req.status),
                const SizedBox(height: 10),
                Text('Customer: ${req.customerName} (${req.customerPhone})'),
                Text('Category: ${req.type.label}'),
                Text('Pickup: ${req.pickupAddress}'),
                Text('Destination: ${req.destinationAddress}'),
                Text(
                  'Schedule: ${DateFormat('MMM d, y').format(req.scheduledDate)} • ${req.scheduledTimeSlot}',
                ),
                Text(
                  'Payment: ${req.paymentMethod.label} • ${AppStrings.currencySymbol}${req.totalEstimatedAmount.toStringAsFixed(2)}',
                ),
                if (req.itemDescription != null)
                  Text('Item: ${req.itemDescription}'),
                if (req.itemsList != null) Text('Errand List: ${req.itemsList}'),
                if (req.specialInstructions != null)
                  Text('Instructions: ${req.specialInstructions}'),
                if (req.riderId != null) Text('Assigned Rider: ${req.riderId}'),
                if (req.cancellationReason != null)
                  Text(
                    'Note: ${req.cancellationReason}',
                    style: const TextStyle(color: AppColors.error),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          if (req.status == RequestStatus.pending ||
              req.status == RequestStatus.underReview) ...[
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _showRejectDialog(context, req.id, dash, adminName);
              },
              child: const Text(
                'Reject',
                style: TextStyle(color: AppColors.error),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                dash.approveRequest(req.id, adminName);
                Navigator.pop(ctx);
              },
              child: const Text('Approve'),
            ),
          ],
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(
    BuildContext context,
    String requestId,
    AdminDashboardProvider dash,
    String adminName,
  ) {
    final ctrl = TextEditingController();
    final key = GlobalKey<FormState>();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Request'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: ctrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Rejection Reason (Required)',
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter a rejection reason.'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              if (!key.currentState!.validate()) return;
              dash.rejectRequest(requestId, ctrl.text, adminName);
              Navigator.pop(ctx);
            },
            child: const Text('Confirm Reject'),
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
    final items = _applyFilters(dash.requests);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Service Request Management',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 340,
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search request ID, customer, or service...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _filters.map((f) {
              final selected = _activeFilter == f;
              return ChoiceChip(
                label: Text(f),
                selected: selected,
                onSelected: (_) => setState(() => _activeFilter = f),
                selectedColor: AppColors.primaryPurple,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppColors.primaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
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
                  DataColumn(label: Text('Request ID')),
                  DataColumn(label: Text('Customer')),
                  DataColumn(label: Text('Service Type')),
                  DataColumn(label: Text('Scheduled')),
                  DataColumn(label: Text('Est. Fee')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Assigned Rider')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: items.map((r) {
                  return DataRow(
                    cells: [
                      DataCell(Text(r.id)),
                      DataCell(Text(r.customerName)),
                      DataCell(Text(r.serviceName)),
                      DataCell(
                        Text(
                          '${DateFormat('MMM d').format(r.scheduledDate)} • ${r.scheduledTimeSlot}',
                        ),
                      ),
                      DataCell(
                        Text(
                          '${AppStrings.currencySymbol}${r.totalEstimatedAmount.toStringAsFixed(0)}',
                        ),
                      ),
                      DataCell(StatusBadge(status: r.status)),
                      DataCell(Text(r.riderId ?? 'Unassigned')),
                      DataCell(
                        TextButton(
                          onPressed: () =>
                              _showRequestDetails(context, r, dash, adminName),
                          child: const Text('Manage'),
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
