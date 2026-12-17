import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/request_model.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 18: Rate and Review Screen
class RateReviewScreen extends StatefulWidget {
  const RateReviewScreen({super.key, required this.requestId});

  final String requestId;

  @override
  State<RateReviewScreen> createState() => _RateReviewScreenState();
}

class _RateReviewScreenState extends State<RateReviewScreen> {
  final _commentController = TextEditingController();
  final _issueController = TextEditingController();
  int _rating = 5;
  bool _reportProblem = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    _issueController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write a short review before submitting.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await context.read<RequestProvider>().submitReview(
          requestId: widget.requestId,
          rating: _rating,
          comment: _commentController.text,
          reportedIssue: _reportProblem ? _issueController.text : null,
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you for your feedback!'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final requestProvider = context.watch<RequestProvider>();
    final request = requestProvider.getById(widget.requestId);

    if (request == null || request.status != RequestStatus.completed) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Rate & Review'),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Reviews are only available for completed requests.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ),
        ),
      );
    }

    final rider = requestProvider.getRiderForRequest(request);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Rate & Review',
        subtitle: request.id,
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 560,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.lightPurpleTint,
                      child: Text(
                        (rider?.name.isNotEmpty ?? false)
                            ? rider!.name[0]
                            : 'R',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      rider?.name ?? 'Assigned Rider',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      request.serviceName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final star = index + 1;
                        return IconButton(
                          onPressed: () => setState(() => _rating = star),
                          icon: Icon(
                            star <= _rating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: AppColors.accentOrange,
                            size: 38,
                          ),
                        );
                      }),
                    ),
                    Text(
                      '$_rating out of 5 stars',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              CustomTextField(
                label: 'Write Your Review',
                controller: _commentController,
                hintText: 'How was the delivery or errand experience?',
                maxLines: 4,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: _reportProblem,
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.accentOrange,
                title: const Text(
                  'Report a delivery problem',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                onChanged: (val) => setState(() => _reportProblem = val),
              ),
              if (_reportProblem) ...[
                const SizedBox(height: 8),
                CustomTextField(
                  label: 'Describe the Problem',
                  controller: _issueController,
                  hintText: 'Missing item, late arrival, damaged parcel, etc.',
                  maxLines: 3,
                ),
              ],
              const SizedBox(height: 22),
              CustomButton(
                label: 'Submit Feedback',
                variant: CustomButtonVariant.accent,
                isLoading: _isSubmitting,
                onPressed: _submitReview,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
