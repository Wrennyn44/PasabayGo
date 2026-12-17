import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/custom_text_field.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/models/rider_profile_model.dart';
import 'package:pasabaygo/rider/providers/rider_auth_provider.dart';
import 'package:pasabaygo/rider/providers/rider_provider.dart';

/// RIDER SCREEN 17: Vehicle Information Screen
class VehicleInfoScreen extends StatefulWidget {
  const VehicleInfoScreen({super.key});

  @override
  State<VehicleInfoScreen> createState() => _VehicleInfoScreenState();
}

class _VehicleInfoScreenState extends State<VehicleInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _vehicleType;
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _plateController;
  late final TextEditingController _colorController;

  static const List<String> _vehicleTypes = [
    'Motorcycle',
    'Scooter / E-Bike',
    'Bicycle',
    'Sedan / Car',
    'Van / Utility',
  ];

  @override
  void initState() {
    super.initState();
    final v = context.read<RiderAuthProvider>().currentRider?.vehicle;
    _vehicleType =
        _vehicleTypes.contains(v?.vehicleType) ? v!.vehicleType : 'Motorcycle';
    _brandController = TextEditingController(text: v?.brand ?? '');
    _modelController = TextEditingController(text: v?.model ?? '');
    _plateController = TextEditingController(text: v?.plateNumber ?? '');
    _colorController = TextEditingController(text: v?.color ?? '');
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _plateController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _submitForApproval() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<RiderAuthProvider>();
    final rider = auth.currentRider;
    if (rider == null) return;

    final updated = await context.read<RiderProvider>().submitVehicleForApproval(
          current: rider,
          vehicle: VehicleInfoModel(
            vehicleType: _vehicleType,
            brand: _brandController.text.trim(),
            model: _modelController.text.trim(),
            plateNumber: _plateController.text.trim(),
            color: _colorController.text.trim(),
          ),
        );
    auth.setUpdatedRider(updated);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vehicle information submitted for administrator approval.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rider = context.watch<RiderAuthProvider>().currentRider;
    final isSaving = context.watch<RiderProvider>().isSaving;

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Vehicle Information',
        subtitle: 'Registered delivery vehicle details',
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
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lightPurpleTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_outlined,
                        color: AppColors.primaryPurple,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Approval Status: ${rider?.vehicle.approvalStatus ?? 'Approved'}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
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
                  initialValue: _vehicleType,
                  items: _vehicleTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _vehicleType = v);
                  },
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Vehicle Brand',
                  controller: _brandController,
                  hintText: 'e.g. Honda, Yamaha',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required.' : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Vehicle Model',
                  controller: _modelController,
                  hintText: 'e.g. Click 125i',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required.' : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Plate Number',
                  controller: _plateController,
                  hintText: 'e.g. NXY 4821',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required.' : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Vehicle Color',
                  controller: _colorController,
                  hintText: 'e.g. Matte Black',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required.' : null,
                ),
                const SizedBox(height: 22),
                CustomButton(
                  label: 'Submit for Admin Approval',
                  variant: CustomButtonVariant.accent,
                  isLoading: isSaving,
                  onPressed: _submitForApproval,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
