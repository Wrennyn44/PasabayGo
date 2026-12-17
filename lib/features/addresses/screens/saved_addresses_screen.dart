import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/address_model.dart';
import '../../../providers/profile_provider.dart';

/// SCREEN 17: Saved Addresses Screen
class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key, this.selectMode = false});

  final bool selectMode;

  Future<void> _showAddressDialog(
    BuildContext context, {
    AddressModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final addressController = TextEditingController(
      text: existing?.fullAddress ?? '',
    );
    final landmarkController = TextEditingController(
      text: existing?.landmark ?? '',
    );
    var selectedLabel = existing?.label ?? AddressLabel.home;
    var setAsDefault = existing?.isDefault ?? false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add New Address' : 'Edit Address'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<AddressLabel>(
                    initialValue: selectedLabel,
                    decoration: const InputDecoration(labelText: 'Label'),
                    items: AddressLabel.values
                        .map(
                          (l) => DropdownMenuItem(
                            value: l,
                            child: Text(l.label),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedLabel = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Full Address',
                      hintText: 'House No., Street, Barangay, City',
                    ),
                    validator: (v) => (v == null || v.trim().length < 6)
                        ? 'Enter a valid address.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: landmarkController,
                    decoration: const InputDecoration(
                      labelText: 'Landmark (Optional)',
                      hintText: 'e.g. Beside Barangay Hall',
                    ),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    value: setAsDefault,
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primaryPurple,
                    title: const Text(
                      'Set as default address',
                      style: TextStyle(fontSize: 13.5),
                    ),
                    onChanged: (v) {
                      setDialogState(() => setAsDefault = v ?? false);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final provider = context.read<ProfileProvider>();
                if (existing == null) {
                  await provider.addAddress(
                    label: selectedLabel,
                    fullAddress: addressController.text,
                    landmark: landmarkController.text,
                    setAsDefault: setAsDefault,
                  );
                } else {
                  await provider.updateAddress(
                    existing.copyWith(
                      label: selectedLabel,
                      fullAddress: addressController.text.trim(),
                      landmark: landmarkController.text.trim(),
                      isDefault: setAsDefault,
                    ),
                  );
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, AddressModel addr) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Address?'),
        content: Text('Remove "${addr.label.label}" (${addr.fullAddress})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await context.read<ProfileProvider>().deleteAddress(addr.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final addresses = provider.addresses;

    return Scaffold(
      appBar: CustomAppBar(
        title: selectMode ? 'Select Saved Address' : 'Saved Addresses',
        subtitle: selectMode
            ? 'Tap an address to use it'
            : 'Manage your Home, Work, and Other addresses',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 640,
        child: Column(
          children: [
            Expanded(
              child: addresses.isEmpty
                  ? const Center(
                      child: Text(
                        'No saved addresses yet.',
                        style: TextStyle(color: AppColors.secondaryText),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: addresses.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final addr = addresses[index];
                        return InkWell(
                          onTap: selectMode
                              ? () => Navigator.of(context).pop(addr)
                              : null,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: addr.isDefault
                                    ? AppColors.primaryPurple
                                    : AppColors.border,
                                width: addr.isDefault ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.lightPurpleTint,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        addr.label.label,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryPurple,
                                        ),
                                      ),
                                    ),
                                    if (addr.isDefault) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.lightOrangeTint,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: const Text(
                                          'Default',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.accentOrange,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const Spacer(),
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 20,
                                        color: AppColors.primaryPurple,
                                      ),
                                      onPressed: () => _showAddressDialog(
                                        context,
                                        existing: addr,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete',
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 20,
                                        color: AppColors.error,
                                      ),
                                      onPressed: () =>
                                          _confirmDelete(context, addr),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  addr.fullAddress,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                if (addr.landmark != null &&
                                    addr.landmark!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Landmark: ${addr.landmark}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                                if (!addr.isDefault && !selectMode) ...[
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () =>
                                        provider.setDefaultAddress(addr.id),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 32),
                                    ),
                                    child: const Text('Set as Default'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: CustomButton(
                label: 'Add New Address',
                variant: CustomButtonVariant.accent,
                icon: Icons.add_location_alt_outlined,
                onPressed: () => _showAddressDialog(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
