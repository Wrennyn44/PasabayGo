import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/profile_provider.dart';

/// Supporting profile screen for updating the customer password.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = context.read<AuthProvider>().currentUser?.email ?? '';
    try {
      await context.read<ProfileProvider>().changePassword(
            email: email,
            currentPassword: _currentController.text,
            newPassword: _newController.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully.'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<ProfileProvider>().isSaving;

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Change Password',
        subtitle: 'Keep your account secure',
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
                  obscureText: _obscure,
                  prefixIcon: Icons.lock_outline_rounded,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Enter your current password.'
                      : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'New Password',
                  controller: _newController,
                  obscureText: _obscure,
                  prefixIcon: Icons.lock_reset_rounded,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'New password must be at least 6 characters.'
                      : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Confirm New Password',
                  controller: _confirmController,
                  obscureText: _obscure,
                  prefixIcon: Icons.lock_reset_rounded,
                  validator: (v) => v != _newController.text
                      ? 'Passwords do not match.'
                      : null,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Update Password',
                  isLoading: isSaving,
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
