import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/responsive_layout.dart';

/// SCREEN 19: Help and Support Screen
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  void _showReportDialog(BuildContext context) {
    final subjectController = TextEditingController();
    final messageController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report a Problem'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                label: 'Subject / Request ID',
                controller: subjectController,
                hintText: 'e.g. PBG-2026-1042',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Details',
                controller: messageController,
                hintText: 'Describe the issue you encountered...',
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
                  content: Text(
                    'Your report has been submitted to PASABAYGO Admin.',
                  ),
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
        title: 'Help & Support',
        subtitle: 'FAQs, policies, and admin assistance',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Contact Admin Card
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
                    'Hotline: (02) 8555-0199  •  Mobile: 0917-555-0100\nEmail: support@pasabaygo.local\nHours: Daily, 7:00 AM – 9:00 PM',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    label: 'Report a Problem',
                    variant: CustomButtonVariant.accent,
                    icon: Icons.report_problem_outlined,
                    onPressed: () => _showReportDialog(context),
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
              question: 'How does PASABAYGO scheduling work?',
              answer:
                  'Choose your preferred date and an available Morning, Afternoon, or Evening slot. Once submitted, an administrator reviews and assigns a nearby rider.',
            ),
            const _FaqTile(
              question: 'How are errand item expenses paid?',
              answer:
                  'For errands like Grocery Shopping or Medicine Pickup, riders provide official store receipts. Certain errands may require your approval before purchase.',
            ),
            const _FaqTile(
              question: 'When can I see my assigned rider details?',
              answer:
                  'Rider name, contact number, vehicle type, and rating become visible as soon as the administrator assigns a rider to your request.',
            ),

            const SizedBox(height: 18),
            const Text(
              'Guidelines & Policies',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 10),
            const _PolicyCard(
              title: 'Delivery Guidelines',
              body:
                  'Ensure packages are properly sealed and labeled. Prohibited items include hazardous materials, illegal goods, and fragile items without protective packaging.',
            ),
            const SizedBox(height: 10),
            const _PolicyCard(
              title: 'Cancellation Policy',
              body:
                  'Customers may cancel requests while status is Pending, Under Review, or Approved. Once a rider is assigned or en route, please contact admin for assistance.',
            ),
            const SizedBox(height: 10),
            const _PolicyCard(
              title: 'Refund & Payment Information',
              body:
                  'Cash on Delivery is settled directly with the rider. Pre-paid GCash or e-wallet payments for cancelled requests are refunded within 1–3 business days.',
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
              height: 1.4,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.title, required this.body});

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
              height: 1.4,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
