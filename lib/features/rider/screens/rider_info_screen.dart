import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 12: Rider Information Screen
class RiderInfoScreen extends StatelessWidget {
  const RiderInfoScreen({
    super.key,
    required this.riderId,
    required this.assignedTask,
  });

  final String riderId;
  final String assignedTask;

  @override
  Widget build(BuildContext context) {
    final rider = context.read<RequestProvider>().getRiderById(riderId);

    if (rider == null) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Rider Information'),
        body: Center(
          child: Text('Rider details will appear once assigned by admin.'),
        ),
      );
    }

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Rider Information',
        subtitle: 'Assigned community rider',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 540,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: AppColors.lightPurpleTint,
                      child: Text(
                        rider.name[0],
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      rider.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightOrangeTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.accentOrange,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${rider.rating.toStringAsFixed(1)} Rating • ${rider.completedTasks} Tasks',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _InfoTile(
                      icon: Icons.phone_outlined,
                      label: 'Contact Number',
                      value: rider.contactNumber,
                    ),
                    const Divider(height: 20),
                    _InfoTile(
                      icon: Icons.two_wheeler_rounded,
                      label: 'Vehicle Type',
                      value: rider.vehicleType,
                    ),
                    if (rider.plateNumber != null) ...[
                      const Divider(height: 20),
                      _InfoTile(
                        icon: Icons.confirmation_number_outlined,
                        label: 'Plate Number',
                        value: rider.plateNumber!,
                      ),
                    ],
                    const Divider(height: 20),
                    _InfoTile(
                      icon: Icons.assignment_outlined,
                      label: 'Assigned Task',
                      value: assignedTask,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              CustomButton(
                label: 'Contact Rider',
                variant: CustomButtonVariant.accent,
                icon: Icons.call_rounded,
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Contact ${rider.name}'),
                      content: Text(
                        'Call or SMS ${rider.contactNumber} regarding $assignedTask.',
                      ),
                      actions: [
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryPurple, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 2),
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
        ),
      ],
    );
  }
}
