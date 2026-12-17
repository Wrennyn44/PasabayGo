import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/notification_model.dart';
import '../../../models/request_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 09: Request Summary and Checkout Screen
class RequestSummaryScreen extends StatelessWidget {
  const RequestSummaryScreen({super.key});

  Future<void> _confirmAndSubmit(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Request'),
        content: const Text(
          'Are you sure you want to submit this request? You can track or cancel it before a rider is dispatched.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Review Again'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Submit Now'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final user = context.read<AuthProvider>().currentUser;
    final requestProvider = context.read<RequestProvider>();
    final notificationProvider = context.read<NotificationProvider>();

    final created = await requestProvider.submitDraft(
      customerName: user?.fullName ?? 'Customer',
      customerPhone: user?.phoneNumber ?? '09170000000',
    );

    notificationProvider.addLocalNotification(
      title: 'Request Submitted',
      message:
          'Your ${created.serviceName} request ${created.id} has been submitted and is pending review.',
      category: NotificationCategory.submitted,
      requestId: created.id,
    );

    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRouter.requestSuccess,
      (route) => route.settings.name == AppRouter.mainShell || route.isFirst,
      arguments: created.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final requestProvider = context.watch<RequestProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final draft = requestProvider.draft;
    final scheduledDateStr = draft.scheduledDate != null
        ? DateFormat('EEE, MMM d, y').format(draft.scheduledDate!)
        : 'Not selected';

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Request Summary',
        subtitle: 'Step 3 of 3 • Review & Checkout',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 640,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Service & Schedule
              _SummaryCard(
                title: 'Service & Schedule',
                children: [
                  _SummaryRow('Category', draft.type.label),
                  _SummaryRow('Service', draft.serviceName),
                  _SummaryRow('Scheduled Date', scheduledDateStr),
                  _SummaryRow(
                    'Time Slot',
                    draft.scheduledTimeSlot ?? 'Not selected',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Addresses
              _SummaryCard(
                title: 'Route & Contact',
                children: [
                  _SummaryRow(
                    draft.type == RequestType.localDelivery
                        ? 'Pickup Address'
                        : 'Store Location',
                    draft.pickupAddress,
                  ),
                  _SummaryRow('Destination Address', draft.destinationAddress),
                  _SummaryRow('Customer', user?.fullName ?? 'Customer'),
                  _SummaryRow('Contact No.', user?.phoneNumber ?? '-'),
                ],
              ),
              const SizedBox(height: 14),

              // Item or Errand Details
              _SummaryCard(
                title: draft.type == RequestType.localDelivery
                    ? 'Package Details'
                    : 'Errand Details',
                children: draft.type == RequestType.localDelivery
                    ? [
                        _SummaryRow('Recipient', draft.recipientName),
                        _SummaryRow('Recipient Phone', draft.recipientContact),
                        _SummaryRow('Item Category', draft.itemCategory),
                        _SummaryRow('Description', draft.itemDescription),
                        _SummaryRow('Package Size', draft.packageSize.label),
                        if (draft.specialInstructions.isNotEmpty)
                          _SummaryRow(
                            'Instructions',
                            draft.specialInstructions,
                          ),
                      ]
                    : [
                        _SummaryRow('Store / Place', draft.storeName),
                        _SummaryRow('Items / Task', draft.itemsList),
                        if (draft.estimatedBudget != null)
                          _SummaryRow(
                            'Est. Budget',
                            '${AppStrings.currencySymbol}${draft.estimatedBudget!.toStringAsFixed(2)}',
                          ),
                        if (draft.specialInstructions.isNotEmpty)
                          _SummaryRow(
                            'Instructions',
                            draft.specialInstructions,
                          ),
                      ],
              ),
              const SizedBox(height: 14),

              // Fee Breakdown
              _SummaryCard(
                title: 'Estimated Fees',
                children: [
                  _SummaryRow(
                    'Estimated Delivery Fee',
                    '${AppStrings.currencySymbol}${draft.baseDeliveryFee.toStringAsFixed(2)}',
                  ),
                  _SummaryRow(
                    'Additional Service Charge',
                    '${AppStrings.currencySymbol}${draft.additionalServiceCharge.toStringAsFixed(2)}',
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Estimated Amount',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryText,
                        ),
                      ),
                      Text(
                        '${AppStrings.currencySymbol}${draft.totalEstimatedAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Payment Methods
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),
              ...PaymentMethod.values.map((method) {
                final selected = draft.paymentMethod == method;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => requestProvider.setPaymentMethod(method),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.lightPurpleTint.withValues(alpha: 0.65)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? AppColors.primaryPurple
                              : AppColors.border,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: selected
                                ? AppColors.primaryPurple
                                : AppColors.secondaryText,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  method.label,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                Text(
                                  method.subtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      label: 'Edit Request',
                      variant: CustomButtonVariant.outline,
                      onPressed: () {
                        Navigator.of(context).popUntil(
                          (route) =>
                              route.settings.name == AppRouter.deliveryRequest ||
                              route.settings.name == AppRouter.errandRequest ||
                              route.isFirst,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      label: 'Confirm Request',
                      variant: CustomButtonVariant.accent,
                      isLoading: requestProvider.isSubmitting,
                      onPressed: () => _confirmAndSubmit(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryPurple,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
