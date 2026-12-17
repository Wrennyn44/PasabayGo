import 'package:geolocator/geolocator.dart';

class RiderLocationResult {
  const RiderLocationResult({
    required this.permissionGranted,
    required this.statusMessage,
    this.latitude,
    this.longitude,
  });

  final bool permissionGranted;
  final String statusMessage;
  final double? latitude;
  final double? longitude;
}

/// Handles location permission requests and current rider coordinates via [Geolocator].
class LocationService {
  Future<RiderLocationResult> requestAndGetLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const RiderLocationResult(
          permissionGranted: false,
          statusMessage:
              'Location services are disabled. Enable GPS to view your current position.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const RiderLocationResult(
          permissionGranted: false,
          statusMessage:
              'Location permission denied. Enable location access in app settings.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );

      return RiderLocationResult(
        permissionGranted: true,
        statusMessage: 'Location permission granted',
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return const RiderLocationResult(
        permissionGranted: false,
        statusMessage:
            'Location hardware unavailable on this device. Use external maps for navigation.',
      );
    }
  }
}
