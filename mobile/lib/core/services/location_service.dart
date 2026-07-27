import 'package:geolocator/geolocator.dart';
import 'package:vasool_os/features/collection/domain/entities/geo_position.dart';

abstract interface class LocationService {
  /// Current device position, or `null` if location services are disabled,
  /// permission was denied, or the fix timed out. Never throws — callers
  /// should treat `null` as "fall back to Manual sort".
  Future<GeoPosition?> getCurrentPosition({
    Duration timeout = const Duration(seconds: 8),
  });
}

final class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<GeoPosition?> getCurrentPosition({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return null;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(timeLimit: timeout),
      );
      return GeoPosition(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on Object {
      return null;
    }
  }
}
