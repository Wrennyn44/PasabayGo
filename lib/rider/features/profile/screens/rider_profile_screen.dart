import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/models/rider_profile_model.dart';
import 'package:pasabaygo/rider/providers/rider_auth_provider.dart';
import 'package:pasabaygo/rider/providers/rider_provider.dart';
import 'package:pasabaygo/rider/routing/rider_router.dart';

/// RIDER SCREEN 15: Rider Profile Screen
class RiderProfileScreen extends StatelessWidget {
  const RiderProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to log out of your Rider account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await context.read<RiderAuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      RiderRouter.login,
      (route) => false,
    );
  }

  void _showAvailabilitySheet(BuildContext context, RiderProfileModel rider) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: RiderAvailability.values.map((status) {
            return ListTile(
              leading: Icon(Icons.circle, color: status.color, size: 14),
              title: Text(status.label),
              trailing: rider.availability == status
                  ? const Icon(Icons.check_rounded, color: AppColors.primaryPurple)
                  : null,
              onTap: () async {
                Navigator.pop(ctx);
                final updated =
                    await context.read<RiderProvider>().updateAvailability(
                          current: rider,
                          availability: status,
                        );
                if (context.mounted) {
                  context.read<RiderAuthProvider>().setUpdatedRider(updated);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showPolicyDialog(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content, style: const TextStyle(fontSize: 13.5)),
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
    final rider = context.watch<RiderAuthProvider>().currentRider;
    final hasImage = !kIsWeb &&
        rider?.profileImagePath != null &&
        rider!.profileImagePath!.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Rider Profile'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.lightPurpleTint,
                      backgroundImage: hasImage
                          ? FileImage(File(rider.profileImagePath!))
                          : null,
                      child: !hasImage
                          ? Text(
                              (rider?.firstName.isNotEmpty ?? false)
                                  ? rider!.firstName[0].toUpperCase()
                                  : 'R',
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryPurple,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      rider?.fullName ?? 'Rider Partner',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${rider?.id ?? '-'} • ${rider?.verificationStatus ?? 'Verified'}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${rider?.email ?? '-'} • ${rider?.phoneNumber ?? '-'}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.two_wheeler_rounded,
                          size: 16,
                          color: AppColors.primaryPurple,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${rider?.vehicle.displaySummary ?? '-'} • ★ ${rider?.rating.toStringAsFixed(1) ?? '5.0'}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _MenuSection(
                children: [
                  _MenuItem(
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    onTap: () => Navigator.of(context).pushNamed(
                      RiderRouter.editProfile,
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.lock_outline_rounded,
                    title: 'Change Password',
                    onTap: () => Navigator.of(context).pushNamed(
                      RiderRouter.changePassword,
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.two_wheeler_rounded,
                    title: 'Vehicle Information',
                    onTap: () => Navigator.of(context).pushNamed(
                      RiderRouter.vehicleInfo,
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.toggle_on_outlined,
                    title: 'Availability Settings',
                    showDivider: false,
                    onTap: () {
                      if (rider != null) {
                        _showAvailabilitySheet(context, rider);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _MenuSection(
                children: [
                  _MenuItem(
                    icon: Icons.help_outline_rounded,
                    title: 'Help and Support',
                    onTap: () => Navigator.of(context).pushNamed(
                      RiderRouter.helpSupport,
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.description_outlined,
                    title: 'Terms and Conditions',
                    onTap: () => _showPolicyDialog(
                      context,
                      title: 'Rider Terms & Conditions',
                      content:
                          'Approved PASABAYGO riders agree to handle all customer items with care, upload accurate proof of delivery/receipts, and follow local traffic regulations.',
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    showDivider: false,
                    onTap: () => _showPolicyDialog(
                      context,
                      title: 'Rider Privacy Policy',
                      content:
                          'Rider contact and vehicle details are shared only with customers for active assigned tasks and with administrators for dispatch and payout verification.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                  label: const Text(
                    'Logout',
                    style: TextStyle(color: AppColors.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: AppColors.primaryPurple),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.secondaryText,
          ),
          onTap: onTap,
        ),
        if (showDivider) const Divider(height: 1, indent: 52),
      ],
    );
  }
}
