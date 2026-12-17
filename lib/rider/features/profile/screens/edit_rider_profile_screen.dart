import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/custom_text_field.dart';
import 'package:pasabaygo/core/widgets/image_upload_card.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/providers/rider_auth_provider.dart';
import 'package:pasabaygo/rider/providers/rider_provider.dart';

/// RIDER SCREEN 16: Edit Rider Profile Screen
///
/// Allows updating permitted personal fields while keeping admin approval
/// status read-only.
class EditRiderProfileScreen extends StatefulWidget {
  const EditRiderProfileScreen({super.key});

  @override
  State<EditRiderProfileScreen> createState() => _EditRiderProfileScreenState();
}

class _EditRiderProfileScreenState extends State<EditRiderProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final rider = context.read<RiderAuthProvider>().currentRider;
    _nameController = TextEditingController(text: rider?.fullName ?? '');
    _phoneController = TextEditingController(text: rider?.phoneNumber ?? '');
    _emailController = TextEditingController(text: rider?.email ?? '');
    _imagePath = rider?.profileImagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<RiderAuthProvider>();
    final rider = auth.currentRider;
    if (rider == null) return;

    final updated = await context.read<RiderProvider>().updateProfile(
          current: rider,
          fullName: _nameController.text,
          email: _emailController.text,
          phoneNumber: _phoneController.text,
          profileImagePath: _imagePath,
          clearProfileImage: _imagePath == null,
        );
    auth.setUpdatedRider(updated);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rider profile updated.'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final rider = context.watch<RiderAuthProvider>().currentRider;
    final isSaving = context.watch<RiderProvider>().isSaving;

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Edit Rider Profile',
        subtitle: 'Update permitted personal details',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 560,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ImageUploadCard(
                  title: 'Profile Picture',
                  subtitle: 'Upload a clear rider profile photo.',
                  imagePath: _imagePath,
                  onImageSelected: (p) => setState(() => _imagePath = p),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Full Name',
                  controller: _nameController,
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Please enter your full name.'
                      : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Contact Number',
                  controller: _phoneController,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Enter a valid phone number.'
                      : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Email Address',
                  controller: _emailController,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email address.'
                      : null,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightPurpleTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Rider ID: ${rider?.id ?? '-'} • Status: ${rider?.verificationStatus ?? 'Verified'} (Admin-controlled)',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                CustomButton(
                  label: 'Save Changes',
                  variant: CustomButtonVariant.accent,
                  isLoading: isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
