import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 13: Reports and Analytics
class ReportsAnalyticsScreen extends StatefulWidget {
  const ReportsAnalyticsScreen({super.key});

  @override
  State<ReportsAnalyticsScreen> createState() => _ReportsAnalyticsScreenState();
}

class _ReportsAnalyticsScreenState extends State<ReportsAnalyticsScreen> {
  static const List<String> _categories = [
    'Customer Reports',
    'Rider Reports',
    'Delivery Reports',
    'Errand Reports',
    'Revenue Reports',
    'Payment Reports',
    'Cancellation Reports',
    'Service Performance Reports',
  ];

  String _selectedCategory = 'Delivery Reports';

  void _exportPreview(BuildContext context, String format, String csvData) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Export $_selectedCategory ($format)'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: SelectableText(
              csvData,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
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
    final total = dash.requests.length;
    final cancelled = dash.requests
        .where((r) => r.status == RequestStatus.cancelled)
        .length;
    final cancelRate =
        total == 0 ? 0.0 : (cancelled / total) * 100;

    final csvSummary = [
      'Category,$_selectedCategory',
      'Total Requests,$total',
      'Completed Requests,${dash.completedRequestsCount}',
      'Local Deliveries,${dash.localDeliveryCount}',
      'Errand Services,${dash.errandServiceCount}',
      'Total Revenue,${AppStrings.currencySymbol}${dash.totalRevenue.toStringAsFixed(2)}',
      'Cancellation Rate,${cancelRate.toStringAsFixed(1)}%',
    ].join('\n');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Reports & Analytics',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _exportPreview(context, 'CSV', csvSummary),
                icon: const Icon(Icons.table_view_outlined, size: 18),
                label: const Text('Export CSV'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(125, 40)),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _exportPreview(context, 'PDF', csvSummary),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('Export PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  minimumSize: const Size(125, 40),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((cat) {
              final selected = _selectedCategory == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = cat),
                selectedColor: AppColors.primaryPurple,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppColors.primaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedCategory,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryPurple,
                  ),
                ),
                const Divider(height: 22),
                _ReportRow('Total Requests', '$total'),
                _ReportRow('Completed Deliveries & Errands',
                    '${dash.completedRequestsCount}'),
                _ReportRow('Local Delivery Count', '${dash.localDeliveryCount}'),
                _ReportRow('Errand Service Count', '${dash.errandServiceCount}'),
                _ReportRow(
                  'Total Verified Revenue',
                  '${AppStrings.currencySymbol}${dash.totalRevenue.toStringAsFixed(2)}',
                ),
                _ReportRow(
                  'Cancellation Rate',
                  '${cancelRate.toStringAsFixed(1)}%',
                ),
                _ReportRow(
                  'Registered Customers / Riders',
                  '${dash.totalCustomers} Customers • ${dash.totalRiders} Riders',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.secondaryText,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
