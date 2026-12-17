import 'package:flutter/material.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/custom_text_field.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';

/// RIDER SCREEN 18: Rider Help and Support Screen
class RiderHelpSupportScreen extends StatelessWidget {
  const RiderHelpSupportScreen({super.key});

  void _showReportDialog(BuildContext context, {required String title}) {
    final subjectController = TextEditingController();
    final detailsController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                label: 'Request ID / Subject',
                controller: subjectController,
                hintText: 'e.g. PBG-2026-1042',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Details',
                controller: detailsController,
                hintText: 'Describe the issue...',
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Report sent to PASABAYGO Administrator.'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Rider Help & Support',
        subtitle: 'Guidelines, FAQs, and admin escalation',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.lightPurpleTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Contact Administrator',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Dispatch Hotline: (02) 8555-0199\nEmail: dispatch@pasabaygo.local',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          label: 'Report a Problem',
                          variant: CustomButtonVariant.accent,
                          onPressed: () => _showReportDialog(
                            context,
                            title: 'Report a Problem',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomButton(
                          label: 'Customer Issue',
                          variant: CustomButtonVariant.outline,
                          onPressed: () => _showReportDialog(
                            context,
                            title: 'Report Customer Issue',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Frequently Asked Questions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 10),
            const _FaqTile(
              question: 'How do I receive new delivery or errand tasks?',
              answer:
                  'Set your availability to Available. Once the administrator assigns a request to you, it appears in Assigned Tasks and you receive a notification.',
            ),
            const _FaqTile(
              question: 'What if I cannot complete an assigned task?',
              answer:
                  'Before accepting, you can decline with a reason. During an active task, use Report Unable to Complete and notify the administrator.',
            ),
            const SizedBox(height: 18),
            const Text(
              'Rider Guidelines',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 10),
            const _GuidelineCard(
              title: 'Delivery Guidelines',
              body:
                  'Verify recipient identity before handover and upload a clear Proof of Delivery photo before marking the task Completed.',
            ),
            const SizedBox(height: 10),
            const _GuidelineCard(
              title: 'Safety Guidelines',
              body:
                  'Always wear a helmet, obey traffic laws, and secure parcels properly before riding.',
            ),
            const SizedBox(height: 10),
            const _GuidelineCard(
              title: 'Errand Service Guidelines',
              body:
                  'Double-check item lists and upload official store receipts when purchasing groceries, medicines, or paying bills.',
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryText,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Text(
            answer,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _GuidelineCard extends StatelessWidget {
  const _GuidelineCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryPurple,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
