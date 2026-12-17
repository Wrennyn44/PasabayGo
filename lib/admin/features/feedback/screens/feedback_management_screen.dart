import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 14: Feedback and Complaint Management
class FeedbackManagementScreen extends StatefulWidget {
  const FeedbackManagementScreen({super.key});

  @override
  State<FeedbackManagementScreen> createState() =>
      _FeedbackManagementScreenState();
}

class _FeedbackManagementScreenState extends State<FeedbackManagementScreen> {
  int? _starFilter;

  void _showRespondDialog(
    BuildContext context,
    String reviewId,
    AdminDashboardProvider dash,
    String adminName,
  ) {
    final ctrl = TextEditingController(
      text: dash.getReviewResponse(reviewId) ?? '',
    );
    var resolved = dash.isReviewResolved(reviewId);
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Respond to Feedback'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Administrator Response',
                ),
              ),
              CheckboxListTile(
                value: resolved,
                contentPadding: EdgeInsets.zero,
                title: const Text('Mark complaint/feedback as resolved'),
                onChanged: (v) => setStateDialog(() => resolved = v ?? false),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                dash.respondToReview(
                  reviewId: reviewId,
                  response: ctrl.text,
                  markResolved: resolved,
                  adminName: adminName,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final adminName =
        context.watch<AdminAuthProvider>().currentAdmin?.fullName ?? 'Admin';
    final reviews = dash.reviews.where((r) {
      return _starFilter == null || r.rating == _starFilter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Feedback & Complaints',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All Ratings'),
                selected: _starFilter == null,
                onSelected: (_) => setState(() => _starFilter = null),
                selectedColor: AppColors.primaryPurple,
                labelStyle: TextStyle(
                  color: _starFilter == null
                      ? Colors.white
                      : AppColors.primaryText,
                ),
              ),
              ...List.generate(5, (i) {
                final star = 5 - i;
                final selected = _starFilter == star;
                return ChoiceChip(
                  label: Text('$star ★'),
                  selected: selected,
                  onSelected: (_) => setState(() => _starFilter = star),
                  selectedColor: AppColors.primaryPurple,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.primaryText,
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 16),
          ...reviews.map((r) {
            final response = dash.getReviewResponse(r.id);
            final isResolved = dash.isReviewResolved(r.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${r.requestId} • ${r.serviceName} (Rider: ${r.riderName})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '★' * r.rating,
                        style: const TextStyle(color: AppColors.accentOrange),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(r.comment),
                  if (r.reportedIssue != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Complaint: ${r.reportedIssue}',
                      style: const TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (response != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Admin Response: $response',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.primaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        DateFormat('MMM d, y').format(r.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (isResolved)
                        const Chip(
                          label: Text('Resolved'),
                          backgroundColor: AppColors.lightSuccessTint,
                        ),
                      const Spacer(),
                      TextButton(
                        onPressed: () =>
                            _showRespondDialog(context, r.id, dash, adminName),
                        child: const Text('Respond / Resolve'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
