import 'package:geolocator/geolocator.dart';

enum LocationStatus { granted, denied, serviceOff }

/// The answer of a location request.
class LocationResult {
  const LocationResult.granted(this.latitude, this.longitude)
    : status = LocationStatus.granted;

  const LocationResult.denied()
    : status = LocationStatus.denied,
      latitude = null,
      longitude = null;

  const LocationResult.serviceOff()
    : status = LocationStatus.serviceOff,
      latitude = null,
      longitude = null;

  final LocationStatus status;
  final double? latitude;
  final double? longitude;
}

/// Reads the position of the phone. The map screen depends on this class
/// only, so tests can use a fake and never touch GPS.
abstract class LocationService {
  Future<LocationResult> current();
}

/// The real service. It checks that location is on, asks for permission,
/// then reads the GPS position.
class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationResult> current() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return const LocationResult.serviceOff();

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return const LocationResult.denied();
    }

    final position = await _readPosition();
    return LocationResult.granted(position.latitude, position.longitude);
  }

  Future<Position> _readPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } catch (_) {
      // No fresh fix (common indoors): use the last known position.
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return last;
      rethrow;
    }
  }
}
