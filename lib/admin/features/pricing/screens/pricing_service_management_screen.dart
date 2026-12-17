import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/admin/models/admin_models.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 11: Pricing and Service Management
class PricingServiceManagementScreen extends StatelessWidget {
  const PricingServiceManagementScreen({super.key});

  void _editRuleDialog(
    BuildContext context,
    PricingServiceRuleModel? existing,
    AdminDashboardProvider dash,
    String adminName,
  ) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final baseCtrl = TextEditingController(
      text: existing?.baseFee.toStringAsFixed(0) ?? '80',
    );
    final distCtrl = TextEditingController(
      text: existing?.distanceFeePerKm.toStringAsFixed(0) ?? '10',
    );
    final addCtrl = TextEditingController(
      text: existing?.additionalCharge.toStringAsFixed(0) ?? '20',
    );
    final zoneCtrl = TextEditingController(
      text: existing?.zoneName ?? 'Metro Manila Core',
    );
    var type = existing?.type ?? RequestType.localDelivery;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(existing == null ? 'Add Service Rule' : 'Edit ${existing.name}'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Service Name'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<RequestType>(
                    initialValue: type,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: RequestType.values
                        .map(
                          (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setStateDialog(() => type = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: baseCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Base Fee (₱)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: distCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Distance Fee / km (₱)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: addCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Additional Service Charge (₱)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: zoneCtrl,
                    decoration: const InputDecoration(labelText: 'Delivery Zone'),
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
              onPressed: () {
                final updated = PricingServiceRuleModel(
                  id: existing?.id ??
                      'srv_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  type: type,
                  baseFee: double.tryParse(baseCtrl.text) ?? 75,
                  distanceFeePerKm: double.tryParse(distCtrl.text) ?? 10,
                  sizeSurcharge: existing?.sizeSurcharge ?? 25,
                  additionalCharge: double.tryParse(addCtrl.text) ?? 0,
                  isEnabled: existing?.isEnabled ?? true,
                  zoneName: zoneCtrl.text.trim(),
                );
                dash.savePricingRule(updated, adminName);
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final adminName =
        context.watch<AdminAuthProvider>().currentAdmin?.fullName ?? 'Admin';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Pricing & Service Management',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () =>
                    _editRuleDialog(context, null, dash, adminName),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Service'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  minimumSize: const Size(140, 44),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...dash.pricingRules.map(
            (rule) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rule.name} (${rule.type.label})',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Base: ${AppStrings.currencySymbol}${rule.baseFee.toStringAsFixed(0)} • '
                          'Distance: ${AppStrings.currencySymbol}${rule.distanceFeePerKm.toStringAsFixed(0)}/km • '
                          'Zone: ${rule.zoneName}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: rule.isEnabled,
                    activeThumbColor: AppColors.primaryPurple,
                    onChanged: (v) => dash.savePricingRule(
                      rule.copyWith(isEnabled: v),
                      adminName,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        _editRuleDialog(context, rule, dash, adminName),
                    child: const Text('Edit'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
