import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/image_upload_card.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/address_model.dart';
import '../../../providers/profile_provider.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 07: Errand Request Screen
class ErrandRequestScreen extends StatefulWidget {
  const ErrandRequestScreen({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  State<ErrandRequestScreen> createState() => _ErrandRequestScreenState();
}

class _ErrandRequestScreenState extends State<ErrandRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _storeLocationController = TextEditingController();
  final _deliveryAddressController = TextEditingController();
  final _itemsListController = TextEditingController();
  final _budgetController = TextEditingController();
  final _instructionsController = TextEditingController();

  static const List<String> _errandCategories = [
    'Grocery Shopping',
    'Medicine Pickup',
    'Food Pickup',
    'Bill Payment Assistance',
    'Other Personal Errands',
  ];

  late String _selectedCategory;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final draft = context.read<RequestProvider>().draft;
    final defaultAddr = context.read<ProfileProvider>().defaultAddress;

    _selectedCategory = widget.initialCategory ?? draft.serviceName;
    if (!_errandCategories.contains(_selectedCategory)) {
      _selectedCategory = _errandCategories.first;
    }

    _storeNameController.text = draft.storeName;
    _storeLocationController.text = draft.pickupAddress;
    _deliveryAddressController.text = draft.destinationAddress.isNotEmpty
        ? draft.destinationAddress
        : (defaultAddr?.fullAddress ?? '');
    _itemsListController.text = draft.itemsList;
    if (draft.estimatedBudget != null) {
      _budgetController.text = draft.estimatedBudget!.toStringAsFixed(0);
    }
    _instructionsController.text = draft.specialInstructions;
    _imagePath = draft.imagePath;
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _storeLocationController.dispose();
    _deliveryAddressController.dispose();
    _itemsListController.dispose();
    _budgetController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _pickSavedAddress() async {
    final result = await Navigator.of(context).pushNamed(
      AppRouter.savedAddresses,
      arguments: true,
    );
    if (result is AddressModel && mounted) {
      setState(() {
        _deliveryAddressController.text = result.fullAddress;
      });
    }
  }

  void _continueToSchedule() {
    if (!_formKey.currentState!.validate()) return;

    final parsedBudget = double.tryParse(_budgetController.text.trim());

    context.read<RequestProvider>().updateErrandDetails(
          serviceName: _selectedCategory,
          storeName: _storeNameController.text,
          storeLocation: _storeLocationController.text,
          deliveryAddress: _deliveryAddressController.text,
          itemsList: _itemsListController.text,
          estimatedBudget: parsedBudget,
          specialInstructions: _instructionsController.text,
          imagePath: _imagePath,
        );

    Navigator.of(context).pushNamed(AppRouter.schedule);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Errand Request',
        subtitle: 'Step 1 of 3 • Errand & Shopping Details',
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
                // Errand Category
                const Text(
                  'Errand Category',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  items: _errandCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
                const SizedBox(height: 16),

                // Store or Establishment Name
                CustomTextField(
                  label: 'Store or Establishment Name',
                  controller: _storeNameController,
                  hintText: 'e.g. Mercury Drug, Puregold, Meralco Bayad Center',
                  prefixIcon: Icons.storefront_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Please enter the store or establishment name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Store Location
                CustomTextField(
                  label: 'Store Location',
                  controller: _storeLocationController,
                  hintText: 'Branch, street, or barangay',
                  prefixIcon: Icons.place_outlined,
                  maxLines: 2,
                  validator: (v) {
                    if (v == null || v.trim().length < 5) {
                      return 'Please enter the store location.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Customer Delivery Address
                CustomTextField(
                  label: 'Your Delivery Address',
                  controller: _deliveryAddressController,
                  hintText: 'Where should the rider deliver after the errand?',
                  prefixIcon: Icons.home_outlined,
                  maxLines: 2,
                  suffixIcon: IconButton(
                    tooltip: 'Choose from Saved Addresses',
                    icon: const Icon(
                      Icons.bookmarks_outlined,
                      color: AppColors.primaryPurple,
                    ),
                    onPressed: _pickSavedAddress,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().length < 6) {
                      return 'Please enter your delivery address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // List of Items / Task Instructions
                CustomTextField(
                  label: 'Items to Purchase or Task Instructions',
                  controller: _itemsListController,
                  hintText:
                      'List exact item names, quantities, brands, or bill account details',
                  prefixIcon: Icons.checklist_rounded,
                  maxLines: 4,
                  validator: (v) {
                    if (v == null || v.trim().length < 4) {
                      return 'Please list the items or task instructions.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Estimated Shopping Budget
                CustomTextField(
                  label:
                      'Estimated Shopping / Payment Budget (${AppStrings.currencySymbol})',
                  controller: _budgetController,
                  hintText: 'e.g. 500',
                  prefixIcon: Icons.account_balance_wallet_outlined,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    if (v != null && v.trim().isNotEmpty) {
                      final parsed = double.tryParse(v.trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a valid positive budget amount.';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Additional Instructions
                CustomTextField(
                  label: 'Additional Instructions (Optional)',
                  controller: _instructionsController,
                  hintText: 'Substitutions allowed, call before buying, etc.',
                  prefixIcon: Icons.note_alt_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                // Optional Reference Image Upload
                ImageUploadCard(
                  title: 'Reference Photo / List (Optional)',
                  subtitle:
                      'Upload a prescription, bill photo, or product reference.',
                  imagePath: _imagePath,
                  onImageSelected: (path) => setState(() => _imagePath = path),
                ),
                const SizedBox(height: 16),

                // Expense & Receipt Notice
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lightOrangeTint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.accentOrange.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.receipt_long_rounded,
                        color: AppColors.accentOrange,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Note: Certain errands may require your approval of actual item expenses and supporting official receipts before reimbursement.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: AppColors.primaryText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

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
