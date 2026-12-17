import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/image_upload_card.dart';
import '../../../core/widgets/pasabay_map_widget.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/address_model.dart';
import '../../../models/request_model.dart';
import '../../../providers/profile_provider.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 06: Local Delivery Request Screen
class LocalDeliveryRequestScreen extends StatefulWidget {
  const LocalDeliveryRequestScreen({super.key, this.initialServiceName});

  final String? initialServiceName;

  @override
  State<LocalDeliveryRequestScreen> createState() =>
      _LocalDeliveryRequestScreenState();
}

class _LocalDeliveryRequestScreenState
    extends State<LocalDeliveryRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pickupController = TextEditingController();
  final _destinationController = TextEditingController();
  final _recipientNameController = TextEditingController();
  final _recipientContactController = TextEditingController();
  final _itemDescriptionController = TextEditingController();
  final _instructionsController = TextEditingController();

  static const List<String> _deliveryServices = [
    'Package Delivery',
    'Document Delivery',
    'Grocery Delivery',
    'Item Pickup and Drop-off',
  ];

  static const List<String> _itemCategories = [
    'Parcel / Box',
    'Documents',
    'Food / Baked Goods',
    'Groceries',
    'Electronics / Fragile',
    'Clothing / Personal Items',
  ];

  late String _selectedService;
  String _selectedCategory = _itemCategories.first;
  PackageSize _selectedSize = PackageSize.small;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final draft = context.read<RequestProvider>().draft;
    final defaultAddr = context.read<ProfileProvider>().defaultAddress;

    _selectedService = widget.initialServiceName ?? draft.serviceName;
    if (!_deliveryServices.contains(_selectedService)) {
      _selectedService = _deliveryServices.first;
    }

    _pickupController.text = draft.pickupAddress.isNotEmpty
        ? draft.pickupAddress
        : (defaultAddr?.fullAddress ?? '');
    _destinationController.text = draft.destinationAddress;
    _recipientNameController.text = draft.recipientName;
    _recipientContactController.text = draft.recipientContact;
    _itemDescriptionController.text = draft.itemDescription;
    _instructionsController.text = draft.specialInstructions;
    _selectedCategory = _itemCategories.contains(draft.itemCategory)
        ? draft.itemCategory
        : _itemCategories.first;
    _selectedSize = draft.packageSize;
    _imagePath = draft.imagePath;
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    _recipientNameController.dispose();
    _recipientContactController.dispose();
    _itemDescriptionController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _pickSavedAddress(TextEditingController targetController) async {
    final result = await Navigator.of(context).pushNamed(
      AppRouter.savedAddresses,
      arguments: true,
    );
    if (result is AddressModel && mounted) {
      setState(() {
        targetController.text = result.fullAddress;
      });
    }
  }

  void _continueToSchedule() {
    if (!_formKey.currentState!.validate()) return;

    context.read<RequestProvider>().updateDeliveryDetails(
          serviceName: _selectedService,
          pickupAddress: _pickupController.text,
          destinationAddress: _destinationController.text,
          recipientName: _recipientNameController.text,
          recipientContact: _recipientContactController.text,
          itemCategory: _selectedCategory,
          itemDescription: _itemDescriptionController.text,
          packageSize: _selectedSize,
          specialInstructions: _instructionsController.text,
          imagePath: _imagePath,
        );

    Navigator.of(context).pushNamed(AppRouter.schedule);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Local Delivery Request',
        subtitle: 'Step 1 of 3 • Package & Route Details',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 640,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Service Dropdown
                const Text(
                  'Delivery Service Type',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedService,
                  items: _deliveryServices
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedService = val);
                  },
                ),
                const SizedBox(height: 16),

                // Pickup Location
                CustomTextField(
                  label: 'Pickup Location',
                  controller: _pickupController,
                  hintText: 'Enter pickup street, barangay, city',
                  prefixIcon: Icons.my_location_rounded,
                  maxLines: 2,
                  suffixIcon: IconButton(
                    tooltip: 'Choose from Saved Addresses',
                    icon: const Icon(
                      Icons.bookmarks_outlined,
                      color: AppColors.primaryPurple,
                    ),
                    onPressed: () => _pickSavedAddress(_pickupController),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().length < 6) {
                      return 'Please enter a valid pickup address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Destination Location
                CustomTextField(
                  label: 'Destination Location',
                  controller: _destinationController,
                  hintText: 'Enter drop-off street, barangay, city',
                  prefixIcon: Icons.location_on_rounded,
                  maxLines: 2,
                  suffixIcon: IconButton(
                    tooltip: 'Choose from Saved Addresses',
                    icon: const Icon(
                      Icons.bookmarks_outlined,
                      color: AppColors.primaryPurple,
                    ),
                    onPressed: () => _pickSavedAddress(_destinationController),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().length < 6) {
                      return 'Please enter a valid destination address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Interactive Leaflet / OpenStreetMap Route Preview
                PasabayMapWidget(
                  height: 170,
                  pickupLabel: _pickupController.text.isNotEmpty
                      ? _pickupController.text
                      : 'Pickup Location',
                  destinationLabel: _destinationController.text.isNotEmpty
                      ? _destinationController.text
                      : 'Destination Location',
                ),
                const SizedBox(height: 18),

                // Recipient Details
                CustomTextField(
                  label: 'Recipient Name',
                  controller: _recipientNameController,
                  hintText: 'Full name of receiver',
                  prefixIcon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Please enter the recipient name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Recipient Contact Number',
                  controller: _recipientContactController,
                  hintText: 'e.g. 09171234567',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().length < 10) {
                      return 'Please enter a valid contact number.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Item Category
                const Text(
                  'Item Category',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  items: _itemCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
                const SizedBox(height: 14),

                // Item Description
                CustomTextField(
                  label: 'Item Description',
                  controller: _itemDescriptionController,
                  hintText: 'Describe the item(s) to be delivered',
                  prefixIcon: Icons.inventory_2_outlined,
                  maxLines: 2,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Please describe the item.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Package Size
                const Text(
                  'Package Size',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                ...PackageSize.values.map(
                  (size) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedSize = size),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedSize == size
                              ? AppColors.lightPurpleTint.withValues(alpha: 0.65)
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _selectedSize == size
                                ? AppColors.primaryPurple
                                : AppColors.border,
                            width: _selectedSize == size ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _selectedSize == size
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: _selectedSize == size
                                  ? AppColors.primaryPurple
                                  : AppColors.secondaryText,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    size.label,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryText,
                                    ),
                                  ),
                                  Text(
                                    size.subtitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              size.additionalFee == 0
                                  ? 'Base'
                                  : '+${AppStrings.currencySymbol}${size.additionalFee.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Special Delivery Instructions
                CustomTextField(
                  label: 'Special Delivery Instructions (Optional)',
                  controller: _instructionsController,
                  hintText: 'Gate code, landmarks, fragile handling notes...',
                  prefixIcon: Icons.note_alt_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                // Optional Package Image Upload
                ImageUploadCard(
                  title: 'Package Photo (Optional)',
                  subtitle: 'Upload a photo to help the rider identify your parcel.',
                  imagePath: _imagePath,
                  onImageSelected: (path) => setState(() => _imagePath = path),
                ),
                const SizedBox(height: 24),

                CustomButton(
                  label: 'Continue to Schedule',
                  variant: CustomButtonVariant.accent,
                  icon: Icons.calendar_month_rounded,
                  onPressed: _continueToSchedule,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
