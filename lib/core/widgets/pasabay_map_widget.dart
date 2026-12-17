import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../constants/app_colors.dart';

/// Interactive Leaflet/OpenStreetMap map widget powered by [FlutterMap].
///
/// Displays pickup, destination, and optional rider GPS markers with a route
/// polyline and zoom controls.
class PasabayMapWidget extends StatefulWidget {
  const PasabayMapWidget({
    super.key,
    this.height = 200,
    this.pickupLatLng,
    this.destinationLatLng,
    this.riderLatLng,
    this.pickupLabel = 'Pickup',
    this.destinationLabel = 'Destination',
    this.showRoutePolyline = true,
  });

  final double height;
  final LatLng? pickupLatLng;
  final LatLng? destinationLatLng;
  final LatLng? riderLatLng;
  final String pickupLabel;
  final String destinationLabel;
  final bool showRoutePolyline;

  // Default Metro Manila / Quezon City center for local community preview
  static const LatLng defaultCenter = LatLng(14.6349, 121.0450);
  static const LatLng defaultPickup = LatLng(14.6395, 121.0320);
  static const LatLng defaultDestination = LatLng(14.6310, 121.0740);

  @override
  State<PasabayMapWidget> createState() => _PasabayMapWidgetState();
}

class _PasabayMapWidgetState extends State<PasabayMapWidget> {
  final MapController _mapController = MapController();
  double _currentZoom = 13.0;

  void _zoomBy(double delta) {
    _currentZoom = (_currentZoom + delta).clamp(4.0, 18.0);
    _mapController.move(_mapController.camera.center, _currentZoom);
  }

  @override
  Widget build(BuildContext context) {
    final pickup = widget.pickupLatLng ?? PasabayMapWidget.defaultPickup;
    final destination =
        widget.destinationLatLng ?? PasabayMapWidget.defaultDestination;
    final center = widget.riderLatLng ??
        LatLng(
          (pickup.latitude + destination.latitude) / 2,
          (pickup.longitude + destination.longitude) / 2,
        );

    final markers = <Marker>[
      Marker(
        point: pickup,
        width: 40,
        height: 40,
        child: Tooltip(
          message: widget.pickupLabel,
          child: const _MapPin(
            icon: Icons.my_location_rounded,
            color: AppColors.primaryPurple,
          ),
        ),
      ),
      Marker(
        point: destination,
        width: 40,
        height: 40,
        child: Tooltip(
          message: widget.destinationLabel,
          child: const _MapPin(
            icon: Icons.location_on_rounded,
            color: AppColors.accentOrange,
          ),
        ),
      ),
      if (widget.riderLatLng != null)
        Marker(
          point: widget.riderLatLng!,
          width: 42,
          height: 42,
          child: const Tooltip(
            message: 'Rider Location',
            child: _MapPin(
              icon: Icons.two_wheeler_rounded,
              color: AppColors.success,
            ),
          ),
        ),
    ];

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.lightPurpleTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: _currentZoom,
              onPositionChanged: (camera, _) {
                _currentZoom = camera.zoom;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.pasabaygo.app',
              ),
              if (widget.showRoutePolyline)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [pickup, destination],
                      color: AppColors.primaryPurple,
                      strokeWidth: 4.0,
                    ),
                  ],
                ),
              MarkerLayer(markers: markers),
            ],
          ),

          // Zoom controls (Leaflet-style top-left)
          Positioned(
            top: 10,
            left: 10,
            child: Material(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(10),
              elevation: 2,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => _zoomBy(1),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.add_rounded, size: 18),
                    ),
                  ),
                  const Divider(height: 1, thickness: 1),
                  InkWell(
                    onTap: () => _zoomBy(-1),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.remove_rounded, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Attribution badge (bottom-right)
          Positioned(
            bottom: 6,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Leaflet • OpenStreetMap',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
