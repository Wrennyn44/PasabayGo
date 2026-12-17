import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/custom_text_field.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 16: Admin Profile and System Settings
class AdminProfileSettingsScreen extends StatefulWidget {
  const AdminProfileSettingsScreen({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<AdminProfileSettingsScreen> createState() =>
      _AdminProfileSettingsScreenState();
}

class _AdminProfileSettingsScreenState
    extends State<AdminProfileSettingsScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _hoursCtrl;
  late bool _bookingEnabled;

  @override
  void initState() {
    super.initState();
    final admin = context.read<AdminAuthProvider>().currentAdmin;
    final settings = context.read<AdminDashboardProvider>().settings;
    _nameCtrl = TextEditingController(text: admin?.fullName ?? '');
    _emailCtrl = TextEditingController(text: admin?.email ?? '');
    _phoneCtrl = TextEditingController(text: admin?.phoneNumber ?? '');
    _hoursCtrl = TextEditingController(text: settings.operatingHours);
    _bookingEnabled = settings.bookingEnabled;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _hoursCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminAuthProvider>().currentAdmin;
    final dash = context.watch<AdminDashboardProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admin Profile & System Settings',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Role: ${admin?.roleTitle ?? 'Administrator'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryPurple,
                  ),
                ),
                const SizedBox(height: 14),
                CustomTextField(label: 'Full Name', controller: _nameCtrl),
                const SizedBox(height: 12),
                CustomTextField(label: 'Email Address', controller: _emailCtrl),
                const SizedBox(height: 12),
                CustomTextField(label: 'Contact Number', controller: _phoneCtrl),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Operating Hours',
                  controller: _hoursCtrl,
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _bookingEnabled,
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.primaryPurple,
                  title: const Text('Customer Booking Availability Enabled'),
                  onChanged: (v) => setState(() => _bookingEnabled = v),
                ),
                const SizedBox(height: 14),
                Text(
                  'Active Service Areas: ${dash.settings.serviceAreas.join(', ')}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 18),
                CustomButton(
                  label: 'Save Profile & System Settings',
                  variant: CustomButtonVariant.accent,
                  onPressed: () {
                    context.read<AdminAuthProvider>().updateProfile(
                          fullName: _nameCtrl.text,
                          email: _emailCtrl.text,
                          phoneNumber: _phoneCtrl.text,
                        );
                    dash.updateSettings(
                      dash.settings.copyWith(
                        operatingHours: _hoursCtrl.text.trim(),
                        bookingEnabled: _bookingEnabled,
                      ),
                      _nameCtrl.text.trim(),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Administrator settings saved.'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                  label: const Text(
                    'Logout',
                    style: TextStyle(color: AppColors.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
