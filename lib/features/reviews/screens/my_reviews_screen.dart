import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../providers/request_provider.dart';

/// Displays reviews submitted by the customer.
class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reviews = context.watch<RequestProvider>().reviews;

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'My Reviews',
        subtitle: 'Feedback you shared with riders',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 640,
        child: reviews.isEmpty
            ? const Center(
                child: Text(
                  'You have not submitted any reviews yet.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: reviews.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final r = reviews[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              r.riderName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryText,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  i < r.rating
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  size: 18,
                                  color: AppColors.accentOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${r.serviceName} • ${r.requestId}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          r.comment,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.primaryText,
                          ),
                        ),
                        if (r.reportedIssue != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Reported Issue: ${r.reportedIssue}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          DateFormat('MMM d, y').format(r.createdAt),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
