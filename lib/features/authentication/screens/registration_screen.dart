import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../providers/auth_provider.dart';
import '../../../rider/models/rider_profile_model.dart';
import '../../../rider/providers/rider_auth_provider.dart';
import '../../../rider/providers/rider_earnings_provider.dart';
import '../../../rider/providers/rider_notification_provider.dart';
import '../../../rider/providers/rider_task_provider.dart';
import '../../../rider/routing/rider_router.dart';

enum AccountRoleOption { customer, rider }

/// SCREEN 03: Registration Screen (Customer & Rider Role Selection)
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _vehicleBrandController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _plateNumberController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  static const List<String> _vehicleTypes = [
    'Motorcycle',
    'Scooter / E-Bike',
    'Bicycle',
    'Sedan / Car',
  ];

  AccountRoleOption _selectedRole = AccountRoleOption.customer;
  String _selectedVehicleType = 'Motorcycle';
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _vehicleBrandController.dispose();
    _vehicleModelController.dispose();
    _plateNumberController.dispose();
    _vehicleColorController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final customerAuth = context.read<AuthProvider>();
    final riderAuth = context.read<RiderAuthProvider>();
    customerAuth.clearError();
    riderAuth.clearError();

    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Terms and Conditions to continue.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedRole == AccountRoleOption.customer) {
      final success = await customerAuth.register(
        fullName: _nameController.text,
        email: _emailController.text,
        phoneNumber: _phoneController.text,
        password: _passwordController.text,
        homeAddress: _addressController.text,
      );

      if (!mounted) return;
      if (success) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouter.mainShell,
          (route) => false,
        );
      }
    } else {
      final success = await riderAuth.registerRider(
        fullName: _nameController.text,
        email: _emailController.text,
        phoneNumber: _phoneController.text,
        password: _passwordController.text,
        vehicle: VehicleInfoModel(
          vehicleType: _selectedVehicleType,
          brand: _vehicleBrandController.text.trim().isNotEmpty
              ? _vehicleBrandController.text.trim()
              : 'Honda',
          model: _vehicleModelController.text.trim().isNotEmpty
              ? _vehicleModelController.text.trim()
              : 'Click 125i',
          plateNumber: _plateNumberController.text.trim().isNotEmpty
              ? _plateNumberController.text.trim()
              : 'NEW 0001',
          color: _vehicleColorController.text.trim().isNotEmpty
              ? _vehicleColorController.text.trim()
              : 'Black',
        ),
      );

      if (!mounted) return;
      if (success && riderAuth.currentRider != null) {
        final taskProvider = context.read<RiderTaskProvider>();
        final notifProvider = context.read<RiderNotificationProvider>();
        final earningsProvider = context.read<RiderEarningsProvider>();
        await taskProvider.loadTasks(riderAuth.currentRider!.id);
        await notifProvider.loadNotifications();
        await earningsProvider.loadEarnings(taskProvider.tasks);

        if (!mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil(
          RiderRouter.dashboard,
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerAuth = context.watch<AuthProvider>();
    final riderAuth = context.watch<RiderAuthProvider>();
    final isLoading = _selectedRole == AccountRoleOption.customer
        ? customerAuth.isLoading
        : riderAuth.isLoading;
    final errorMessage = _selectedRole == AccountRoleOption.customer
        ? customerAuth.errorMessage
        : riderAuth.errorMessage;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Create Account',
        subtitle: 'Choose Customer or Rider account',
      ),
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          maxWidth: 520,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'I want to register as a:',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _RoleOptionCard(
                          title: 'Customer',
                          subtitle: 'Book deliveries & errands',
                          icon: Icons.person_outline_rounded,
                          selected: _selectedRole == AccountRoleOption.customer,
                          onTap: () {
                            setState(() {
                              _selectedRole = AccountRoleOption.customer;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _RoleOptionCard(
                          title: 'Rider',
                          subtitle: 'Deliver & earn on trips',
                          icon: Icons.two_wheeler_rounded,
                          selected: _selectedRole == AccountRoleOption.rider,
                          onTap: () {
                            setState(() {
                              _selectedRole = AccountRoleOption.rider;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.lightErrorTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        errorMessage,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  CustomTextField(
                    label: 'Full Name',
                    controller: _nameController,
                    hintText: _selectedRole == AccountRoleOption.customer
                        ? 'Juan Dela Cruz'
                        : 'Kerwin Noja',
                    prefixIcon: Icons.person_outline_rounded,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      if (v == null || v.trim().length < 2) {
                        return 'Please enter your full name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Email Address',
                    controller: _emailController,
                    hintText: 'name@email.com',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      if (v == null || !v.contains('@') || !v.contains('.')) {
                        return 'Please enter a valid email address.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Phone Number',
                    controller: _phoneController,
                    hintText: '09171234567',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      if (v == null || v.trim().length < 10) {
                        return 'Please enter a valid mobile number.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  if (_selectedRole == AccountRoleOption.customer) ...[
                    CustomTextField(
                      label: 'Home Address',
                      controller: _addressController,
                      hintText: 'House/Unit No., Street, Barangay, City',
                      prefixIcon: Icons.home_outlined,
                      maxLines: 2,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        if (v == null || v.trim().length < 8) {
                          return 'Please enter your complete home address.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    const Text(
                      'Vehicle Type',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedVehicleType,
                      items: _vehicleTypes
                          .map(
                            (t) => DropdownMenuItem(value: t, child: Text(t)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _selectedVehicleType = v);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Vehicle Brand',
                            controller: _vehicleBrandController,
                            hintText: 'Honda',
                            textInputAction: TextInputAction.next,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required.'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            label: 'Vehicle Model',
                            controller: _vehicleModelController,
                            hintText: 'Click 125i',
                            textInputAction: TextInputAction.next,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required.'
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Plate Number',
                            controller: _plateNumberController,
                            hintText: 'NXY 4821',
                            textInputAction: TextInputAction.next,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required.'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            label: 'Color',
                            controller: _vehicleColorController,
                            hintText: 'Black',
                            textInputAction: TextInputAction.next,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required.'
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  CustomTextField(
                    label: 'Password',
                    controller: _passwordController,
                    hintText: 'Minimum 6 characters',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    validator: (v) {
                      if (v == null || v.length < 6) {
                        return 'Password must be at least 6 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Confirm Password',
                    controller: _confirmPasswordController,
                    hintText: 'Re-enter your password',
                    prefixIcon: Icons.lock_reset_rounded,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() => _obscureConfirm = !_obscureConfirm);
                      },
                    ),
                    validator: (v) {
                      if (v != _passwordController.text) {
                        return 'Passwords do not match.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: _acceptedTerms,
                        activeColor: AppColors.primaryPurple,
                        onChanged: (v) {
                          setState(() => _acceptedTerms = v ?? false);
                        },
                      ),
                      const Expanded(
                        child: Text(
                          'I agree to the PASABAYGO Terms & Conditions and Privacy Policy.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  CustomButton(
                    label: _selectedRole == AccountRoleOption.customer
                        ? 'Create Customer Account'
                        : 'Create Rider Account',
                    variant: CustomButtonVariant.accent,
                    isLoading: isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Already have an account? ',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Back to Login'),
                      ),
                    ],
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

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.lightPurpleTint.withValues(alpha: 0.75)
              : AppColors.lightBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryPurple : AppColors.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 28,
              color: selected ? AppColors.primaryPurple : AppColors.secondaryText,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: selected ? AppColors.primaryPurple : AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
