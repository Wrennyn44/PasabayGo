import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../admin/routing/admin_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/pasabaygo_logo.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../providers/auth_provider.dart';
import '../../../rider/providers/rider_auth_provider.dart';
import '../../../rider/providers/rider_earnings_provider.dart';
import '../../../rider/providers/rider_notification_provider.dart';
import '../../../rider/providers/rider_task_provider.dart';
import '../../../rider/routing/rider_router.dart';

enum LoginRoleOption { customer, rider }

/// SCREEN 02: Unified Customer & Rider Login Screen with Google Sign-In
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  LoginRoleOption _selectedRole = LoginRoleOption.customer;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _rememberMe = auth.rememberMe;
    if (auth.savedIdentifier != null && auth.savedIdentifier!.isNotEmpty) {
      _identifierController.text = auth.savedIdentifier!;
    }
  }

  void _clearFieldsOnRoleSwitch() {
    _identifierController.clear();
    _passwordController.clear();
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _navigateAfterRiderLogin() async {
    final riderAuth = context.read<RiderAuthProvider>();
    if (!mounted || riderAuth.currentRider == null) return;

    final taskProvider = context.read<RiderTaskProvider>();
    final notifProvider = context.read<RiderNotificationProvider>();
    final earningsProvider = context.read<RiderEarningsProvider>();
    await taskProvider.loadTasks(riderAuth.currentRider!.id);
    await notifProvider.loadNotifications();
    await earningsProvider.loadEarnings(taskProvider.tasks);

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(RiderRouter.dashboard);
  }

  Future<void> _submit() async {
    final customerAuth = context.read<AuthProvider>();
    final riderAuth = context.read<RiderAuthProvider>();
    customerAuth.clearError();
    riderAuth.clearError();

    if (!_formKey.currentState!.validate()) return;

    if (_selectedRole == LoginRoleOption.customer) {
      final success = await customerAuth.login(
        identifier: _identifierController.text,
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
      if (!mounted) return;
      if (success) {
        Navigator.of(context).pushReplacementNamed(AppRouter.mainShell);
      }
    } else {
      final success = await riderAuth.login(
        identifier: _identifierController.text,
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
      if (success) {
        await _navigateAfterRiderLogin();
      }
    }
  }

  Future<void> _submitGoogleSignIn() async {
    final customerAuth = context.read<AuthProvider>();
    final riderAuth = context.read<RiderAuthProvider>();
    customerAuth.clearError();
    riderAuth.clearError();

    if (_selectedRole == LoginRoleOption.customer) {
      final success = await customerAuth.loginWithGoogle();
      if (!mounted) return;
      if (success) {
        Navigator.of(context).pushReplacementNamed(AppRouter.mainShell);
      }
    } else {
      final success = await riderAuth.loginWithGoogle();
      if (success) {
        await _navigateAfterRiderLogin();
      }
    }
  }

  void _showForgotPasswordDialog() {
    final resetController = TextEditingController(
      text: _identifierController.text,
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your registered email or phone number to receive password reset instructions.',
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: resetController,
              decoration: const InputDecoration(
                hintText: 'Email or phone number',
              ),
            ),
          ],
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
                    'Password reset instructions sent (mock mode).',
                  ),
                ),
              );
            },
            child: const Text('Send Link'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customerAuth = context.watch<AuthProvider>();
    final riderAuth = context.watch<RiderAuthProvider>();
    final isLoading = _selectedRole == LoginRoleOption.customer
        ? customerAuth.isLoading
        : riderAuth.isLoading;
    final errorMessage = _selectedRole == LoginRoleOption.customer
        ? customerAuth.errorMessage
        : riderAuth.errorMessage;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          maxWidth: 480,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  const Center(child: PasabayGoLogo(size: 70)),
                  const SizedBox(height: 22),
                  const Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedRole == LoginRoleOption.customer
                        ? 'Sign in to book deliveries or schedule everyday errands.'
                        : 'Sign in to manage your assigned deliveries and errands.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Unified Customer / Rider Role Toggle
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.lightBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _RoleTabButton(
                            label: 'Customer',
                            icon: Icons.person_outline_rounded,
                            selected:
                                _selectedRole == LoginRoleOption.customer,
                            onTap: () {
                              setState(() {
                                _selectedRole = LoginRoleOption.customer;
                                _clearFieldsOnRoleSwitch();
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: _RoleTabButton(
                            label: 'Rider',
                            icon: Icons.two_wheeler_rounded,
                            selected: _selectedRole == LoginRoleOption.rider,
                            onTap: () {
                              setState(() {
                                _selectedRole = LoginRoleOption.rider;
                                _clearFieldsOnRoleSwitch();
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.lightErrorTint,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errorMessage,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  CustomTextField(
                    label: 'Email or Phone Number',
                    controller: _identifierController,
                    hintText: _selectedRole == LoginRoleOption.customer
                        ? 'e.g. juan@email.com or 09171234567'
                        : 'e.g. kerwin.noja@pasabaygo.local',
                    prefixIcon: Icons.person_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email or phone number.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Password',
                    controller: _passwordController,
                    hintText: 'Enter your password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password.';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            activeColor: AppColors.primaryPurple,
                            onChanged: (val) {
                              setState(() => _rememberMe = val ?? false);
                            },
                          ),
                          const Text(
                            'Remember me',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: _showForgotPasswordDialog,
                        child: const Text('Forgot Password?'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    label: _selectedRole == LoginRoleOption.customer
                        ? 'Login'
                        : 'Login as Rider',
                    variant: _selectedRole == LoginRoleOption.customer
                        ? CustomButtonVariant.primary
                        : CustomButtonVariant.accent,
                    isLoading: isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 14),

                  // Google Sign-In Option (Supabase Authentication)
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondaryText.withValues(
                              alpha: 0.85,
                            ),
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: isLoading ? null : _submitGoogleSignIn,
                      icon: const Icon(
                        Icons.g_mobiledata_rounded,
                        size: 28,
                        color: AppColors.primaryPurple,
                      ),
                      label: Text(
                        _selectedRole == LoginRoleOption.customer
                            ? 'Continue with Google'
                            : 'Continue with Google (Rider)',
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        foregroundColor: AppColors.primaryText,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed(AppRouter.register);
                        },
                        child: const Text('Create Account'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => Navigator.of(context).pushNamed(
                        AdminRouter.login,
                      ),
                      icon: const Icon(
                        Icons.admin_panel_settings_outlined,
                        size: 16,
                      ),
                      label: const Text('Admin Panel'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleTabButton extends StatelessWidget {
  const _RoleTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : AppColors.secondaryText,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
