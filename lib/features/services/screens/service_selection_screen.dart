import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../models/service_model.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 05: Service Selection Screen
class ServiceSelectionScreen extends StatefulWidget {
  const ServiceSelectionScreen({super.key, this.initialCategory});

  final ServiceCategory? initialCategory;

  @override
  State<ServiceSelectionScreen> createState() => _ServiceSelectionScreenState();
}

class _ServiceSelectionScreenState extends State<ServiceSelectionScreen> {
  ServiceCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  void _selectService(ServiceModel service) {
    final requestProvider = context.read<RequestProvider>();
    if (service.category == ServiceCategory.localDelivery) {
      requestProvider.startDeliveryDraft(serviceName: service.name);
      Navigator.of(context).pushNamed(
        AppRouter.deliveryRequest,
        arguments: service.name,
      );
    } else {
      requestProvider.startErrandDraft(serviceName: service.name);
      Navigator.of(context).pushNamed(
        AppRouter.errandRequest,
        arguments: service.name,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allServices = context.watch<RequestProvider>().services;
    final deliveryServices = allServices
        .where((s) => s.category == ServiceCategory.localDelivery)
        .toList();
    final errandServices = allServices
        .where((s) => s.category == ServiceCategory.errandService)
        .toList();

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Select a Service',
        subtitle: 'Choose Local Delivery or Errand Service',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Category filter pills
            Row(
              children: [
                _FilterChipButton(
                  label: 'All',
                  selected: _selectedCategory == null,
                  onTap: () => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Local Delivery',
                  selected: _selectedCategory == ServiceCategory.localDelivery,
                  onTap: () => setState(
                    () => _selectedCategory = ServiceCategory.localDelivery,
                  ),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Errand Service',
                  selected: _selectedCategory == ServiceCategory.errandService,
                  onTap: () => setState(
                    () => _selectedCategory = ServiceCategory.errandService,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_selectedCategory == null ||
                _selectedCategory == ServiceCategory.localDelivery) ...[
              const _SectionHeader(
                title: 'Local Delivery',
                icon: Icons.local_shipping_rounded,
                color: AppColors.primaryPurple,
              ),
              const SizedBox(height: 10),
              ...deliveryServices.map(
                (s) => _ServiceTile(
                  service: s,
                  accentColor: AppColors.primaryPurple,
                  onSelect: () => _selectService(s),
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (_selectedCategory == null ||
                _selectedCategory == ServiceCategory.errandService) ...[
              const _SectionHeader(
                title: 'Errand Service',
                icon: Icons.shopping_bag_rounded,
                color: AppColors.accentOrange,
              ),
              const SizedBox(height: 10),
              ...errandServices.map(
                (s) => _ServiceTile(
                  service: s,
                  accentColor: AppColors.accentOrange,
                  onSelect: () => _selectService(s),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primaryPurple,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.primaryText,
        fontWeight: FontWeight.w600,
        fontSize: 12.5,
      ),
      backgroundColor: AppColors.background,
      side: BorderSide(
        color: selected ? AppColors.primaryPurple : AppColors.border,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryText,
          ),
        ),
      ],
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.service,
    required this.accentColor,
    required this.onSelect,
  });

  final ServiceModel service;
  final Color accentColor;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(service.icon, color: accentColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    service.description,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Starts at ${AppStrings.currencySymbol}${service.baseFee.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: onSelect,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                minimumSize: const Size(76, 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Select'),
            ),
          ],
        ),
      ),
    );
  }
}
