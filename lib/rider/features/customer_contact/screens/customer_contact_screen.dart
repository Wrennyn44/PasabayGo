import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';

/// RIDER SCREEN 09: Customer Contact Screen
///
/// Only exposes customer contact information for the assigned task.
class CustomerContactScreen extends StatelessWidget {
  const CustomerContactScreen({super.key, required this.requestId});

  final String requestId;

  void _showActionNotice(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = context.watch<RiderTaskProvider>().getById(requestId);

    if (task == null) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Customer Contact'),
        body: Center(
          child: Text('Customer details are only available for assigned tasks.'),
        ),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Customer Contact',
        subtitle: 'Task ${task.requestId}',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 540,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: AppColors.lightPurpleTint,
                      child: Text(
                        task.customerName.isNotEmpty
                            ? task.customerName[0]
                            : 'C',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      task.customerName,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.customerPhone,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Assigned Service: ${task.serviceName}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                label: 'Call Customer',
                variant: CustomButtonVariant.accent,
                icon: Icons.call_rounded,
                onPressed: () => _showActionNotice(
                  context,
                  'Calling Customer',
                  'Dialing ${task.customerName} (${task.customerPhone})...',
                ),
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: 'Send SMS',
                icon: Icons.sms_outlined,
                onPressed: () => _showActionNotice(
                  context,
                  'SMS Customer',
                  'Opening SMS composer for ${task.customerPhone}.',
                ),
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: 'Contact Administrator',
                variant: CustomButtonVariant.outline,
                icon: Icons.support_agent_rounded,
                onPressed: () => _showActionNotice(
                  context,
                  'PASABAYGO Admin Support',
                  'Admin Hotline: (02) 8555-0199\nEmail: support@pasabaygo.local',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
