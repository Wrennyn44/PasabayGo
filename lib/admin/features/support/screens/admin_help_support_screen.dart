import 'package:flutter/material.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';

/// ADMIN SCREEN 18: Admin Help and Support
class AdminHelpSupportScreen extends StatelessWidget {
  const AdminHelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admin Help & Support',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 14),
          _DocCard(
            title: 'User Management Guidelines',
            body:
                'Verify customer complaints before deactivating accounts. Passwords and JWT tokens are never exposed in the dashboard.',
          ),
          _DocCard(
            title: 'Rider Management Guidelines',
            body:
                'Only approve riders after verifying vehicle type, plate number, and identity documents. Only approved and available riders may receive assignments.',
          ),
          _DocCard(
            title: 'Service & Request Workflow',
            body:
                'Pending Customer requests must be reviewed and approved before Rider assignment. Rejected requests require a clear reason.',
          ),
          _DocCard(
            title: 'Technical Support',
            body:
                'Email: techsupport@pasabaygo.local • Hotline: (02) 8555-0199',
          ),
        ],
      ),
    );
  }
}

class _DocCard extends StatelessWidget {
  const _DocCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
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
