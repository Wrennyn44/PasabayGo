import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/custom_app_bar.dart';
import 'package:pasabaygo/core/widgets/custom_button.dart';
import 'package:pasabaygo/core/widgets/pasabay_map_widget.dart';
import 'package:pasabaygo/core/widgets/responsive_layout.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/services/location_service.dart';

/// RIDER SCREEN 08: Map and Route Screen
class MapRouteScreen extends StatefulWidget {
  const MapRouteScreen({super.key, required this.requestId});

  final String requestId;

  @override
  State<MapRouteScreen> createState() => _MapRouteScreenState();
}

class _MapRouteScreenState extends State<MapRouteScreen> {
  final _locationService = LocationService();
  RiderLocationResult? _locationResult;
  bool _isChecking = false;

  Future<void> _requestLocation() async {
    setState(() => _isChecking = true);
    final res = await _locationService.requestAndGetLocation();
    if (!mounted) return;
    setState(() {
      _locationResult = res;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final task = context.watch<RiderTaskProvider>().getById(widget.requestId);

    if (task == null) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Map & Route'),
        body: Center(child: Text('Task not found.')),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Map & Route',
        subtitle: task.requestId,
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 680,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Interactive Leaflet / OpenStreetMap Route Map
              PasabayMapWidget(
                height: 240,
                pickupLabel: task.pickupAddress,
                destinationLabel: task.destinationAddress,
                riderLatLng: (_locationResult != null &&
                        _locationResult!.permissionGranted &&
                        _locationResult!.latitude != null &&
                        _locationResult!.longitude != null)
                    ? LatLng(
                        _locationResult!.latitude!,
                        _locationResult!.longitude!,
                      )
                    : null,
              ),
              if (task.distanceEstimateKm != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Estimated Distance: ~${task.distanceEstimateKm!.toStringAsFixed(1)} km • ~15-20 mins',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Pickup & Destination Locations
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LocationRow(
                      icon: Icons.my_location_rounded,
                      color: AppColors.primaryPurple,
                      label: 'Pickup / Store Location',
                      address: task.pickupAddress,
                    ),
                    const Divider(height: 20),
                    _LocationRow(
                      icon: Icons.location_on_rounded,
                      color: AppColors.accentOrange,
                      label: 'Destination Location',
                      address: task.destinationAddress,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Current Location Permission Card (no fabricated coordinates)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Rider Location',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _locationResult == null
                          ? 'Grant location permission to check your current GPS position.'
                          : (_locationResult!.permissionGranted &&
                                  _locationResult!.latitude != null)
                              ? 'Lat: ${_locationResult!.latitude!.toStringAsFixed(5)}, Lng: ${_locationResult!.longitude!.toStringAsFixed(5)}'
                              : _locationResult!.statusMessage,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      label: 'Check Location Permission',
                      variant: CustomButtonVariant.outline,
                      isLoading: _isChecking,
                      icon: Icons.gps_fixed_rounded,
                      onPressed: _requestLocation,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              CustomButton(
                label: 'Open External Maps Navigation',
                variant: CustomButtonVariant.accent,
                icon: Icons.navigation_rounded,
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('External Navigation'),
                      content: Text(
                        'Ready to launch maps navigation to:\n${task.destinationAddress}',
                      ),
                      actions: [
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.address,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
