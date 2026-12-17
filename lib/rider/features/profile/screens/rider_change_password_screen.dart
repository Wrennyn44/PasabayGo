import 'package:flutter/material.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/custom_text_field.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';

/// Supporting Rider screen for password updates.
class RiderChangePasswordScreen extends StatefulWidget {
  const RiderChangePasswordScreen({super.key});

  @override
  State<RiderChangePasswordScreen> createState() =>
      _RiderChangePasswordScreenState();
}

class _RiderChangePasswordScreenState extends State<RiderChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password updated successfully.'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Change Password',
        subtitle: 'Secure your rider partner account',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 520,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  label: 'Current Password',
                  controller: _currentController,
                  obscureText: true,
                  prefixIcon: Icons.lock_outline_rounded,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Required.' : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'New Password',
                  controller: _newController,
                  obscureText: true,
                  prefixIcon: Icons.lock_reset_rounded,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Minimum 6 characters.'
                      : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Confirm New Password',
                  controller: _confirmController,
                  obscureText: true,
                  prefixIcon: Icons.lock_reset_rounded,
                  validator: (v) => v != _newController.text
                      ? 'Passwords do not match.'
                      : null,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Update Password',
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
