import 'dart:math' as math;

/// One hotel shown on the map.
///
/// In Firestore, a document in the `hotels` collection has the fields
/// `name` (string), `latitude` (number) and `longitude` (number).
class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.description = '',
    this.iconKey = 'hotel',
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String description;

  /// Name of the icon, see [hotelIcons] in hotels_page.dart.
  final String iconKey;

  /// The fields saved in Firestore (the id is the document id).
  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'iconKey': iconKey,
        'latitude': latitude,
        'longitude': longitude,
      };

  /// Builds a hotel from a Firestore document map.
  ///
  /// Returns null when a field is missing or has the wrong type, so one bad
  /// document does not break the whole map.
  static Hotel? tryFromMap(String id, Map<String, dynamic> data) {
    final name = data['name'];
    final lat = data['latitude'];
    final lng = data['longitude'];
    if (name is! String || lat is! num || lng is! num) return null;
    return Hotel(
      id: id,
      name: name,
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
      description: data['description'] is String ? data['description'] : '',
      iconKey: data['iconKey'] is String ? data['iconKey'] : 'hotel',
    );
  }
}

/// Distance in metres between two points on Earth (haversine formula).
double distanceInMetres(double lat1, double lng1, double lat2, double lng2) {
  const earthRadius = 6371000.0;
  double rad(double degrees) => degrees * math.pi / 180;

  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadius * math.asin(math.sqrt(a.clamp(0.0, 1.0).toDouble()));
}

/// The closest hotel and how far away it is.
class NearestHotel {
  const NearestHotel(this.hotel, this.metres);

  final Hotel hotel;
  final double metres;

  /// For example "450 m" or "1.5 km".
  String get distanceText => metres < 1000
      ? '${metres.round()} m'
      : '${(metres / 1000).toStringAsFixed(1)} km';
}

/// Finds the hotel closest to ([lat], [lng]). Returns null for an empty list.
NearestHotel? findNearestHotel(List<Hotel> hotels, double lat, double lng) {
  NearestHotel? best;
  for (final hotel in hotels) {
    final metres = distanceInMetres(lat, lng, hotel.latitude, hotel.longitude);
    if (best == null || metres < best.metres) {
      best = NearestHotel(hotel, metres);
    }
  }
  return best;
}
