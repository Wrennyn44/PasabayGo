import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../providers/auth_provider.dart';

/// SCREEN 15: Customer Profile Screen
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to log out of your PASABAYGO account?',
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
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRouter.login,
      (route) => false,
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
        content: SingleChildScrollView(
          child: Text(
            content,
            style: const TextStyle(fontSize: 13.5, height: 1.45),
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
    final user = context.watch<AuthProvider>().currentUser;
    final hasImage = !kIsWeb &&
        user?.profileImagePath != null &&
        user!.profileImagePath!.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Profile'),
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
              // Customer Summary Card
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
                          ? FileImage(File(user.profileImagePath!))
                          : null,
                      child: !hasImage
                          ? Text(
                              (user?.firstName.isNotEmpty ?? false)
                                  ? user!.firstName[0].toUpperCase()
                                  : 'P',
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
                      user?.fullName ?? 'PASABAYGO Customer',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '-',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.phoneNumber ?? '-',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.home_outlined,
                          size: 16,
                          color: AppColors.primaryPurple,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            user?.homeAddress ?? '-',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.primaryText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Account Options
              _MenuSection(
                children: [
                  _MenuItem(
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRouter.editProfile,
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.lock_outline_rounded,
                    title: 'Change Password',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRouter.changePassword,
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.bookmarks_outlined,
                    title: 'Saved Addresses',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRouter.savedAddresses,
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.payment_rounded,
                    title: 'Payment Methods',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRouter.paymentMethods,
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.star_outline_rounded,
                    title: 'My Reviews',
                    showDivider: false,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRouter.myReviews,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Support & Legal Options
              _MenuSection(
                children: [
                  _MenuItem(
                    icon: Icons.help_outline_rounded,
                    title: 'Help and Support',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRouter.helpSupport,
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.description_outlined,
                    title: 'Terms and Conditions',
                    onTap: () => _showPolicyDialog(
                      context,
                      title: 'Terms and Conditions',
                      content:
                          'PASABAYGO connects customers with verified local riders for package deliveries and everyday errands.\n\n'
                          '1. Prohibited Items: Illegal, hazardous, or perishable unsealed items are not permitted.\n'
                          '2. Errand Expenses: Customers agree to reimburse verified store receipts upon delivery.\n'
                          '3. Cancellations: Free cancellation applies before a rider is dispatched.',
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    showDivider: false,
                    onTap: () => _showPolicyDialog(
                      context,
                      title: 'Privacy Policy',
                      content:
                          'PASABAYGO collects your name, contact number, and delivery addresses solely to fulfill local delivery and errand requests.\n\n'
                          'Your data is transmitted securely over HTTPS and is never sold to third parties.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Logout Button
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
              const SizedBox(height: 12),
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
