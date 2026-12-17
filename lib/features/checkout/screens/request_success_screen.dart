import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 10: Request Success Screen
class RequestSuccessScreen extends StatelessWidget {
  const RequestSuccessScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final request = context.watch<RequestProvider>().getById(requestId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          maxWidth: 520,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: const BoxDecoration(
                    color: AppColors.lightSuccessTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Your Request Has Been Submitted!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'We have received your request and will notify you once an administrator reviews and assigns a rider.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 24),

                if (request != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.lightBackground,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _DetailRow('Reference Number', request.id, bold: true),
                        _DetailRow('Service Type', request.serviceName),
                        _DetailRow(
                          'Scheduled Date',
                          DateFormat('MMM d, y').format(request.scheduledDate),
                        ),
                        _DetailRow('Time Slot', request.scheduledTimeSlot),
                        _DetailRow(
                          'Estimated Total',
                          '${AppStrings.currencySymbol}${request.totalEstimatedAmount.toStringAsFixed(2)}',
                          bold: true,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Current Status',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.secondaryText,
                              ),
                            ),
                            StatusBadge(status: request.status),
                          ],
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 28),
                CustomButton(
                  label: 'Track Request',
                  variant: CustomButtonVariant.accent,
                  icon: Icons.track_changes_rounded,
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(
                      AppRouter.trackRequest,
                      arguments: requestId,
                    );
                  },
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Back to Home',
                  variant: CustomButtonVariant.outline,
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRouter.mainShell,
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppColors.primaryPurple : AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
