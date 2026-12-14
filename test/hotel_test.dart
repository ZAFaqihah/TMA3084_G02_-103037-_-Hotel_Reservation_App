import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/hotel.dart';

void main() {
  group('Hotel.tryFromMap', () {
    test('reads name, latitude and longitude', () {
      final hotel = Hotel.tryFromMap('h1', {
        'name': 'Hotel A',
        'latitude': 1.5,
        'longitude': 110,
      });

      expect(hotel, isNotNull);
      expect(hotel!.id, 'h1');
      expect(hotel.name, 'Hotel A');
      expect(hotel.latitude, 1.5);
      expect(hotel.longitude, 110.0);
    });

    test('returns null when a field is missing', () {
      expect(Hotel.tryFromMap('h1', {'name': 'Hotel A'}), isNull);
    });

    test('returns null when latitude is not a number', () {
      final hotel = Hotel.tryFromMap('h1', {
        'name': 'Hotel A',
        'latitude': 'north',
        'longitude': 110.4,
      });

      expect(hotel, isNull);
    });
  });

  group('distanceInMetres', () {
    test('the same point is zero metres away', () {
      expect(distanceInMetres(1.46829, 110.42905, 1.46829, 110.42905), 0);
    });

    test('one degree of latitude is about 111 km', () {
      expect(distanceInMetres(0, 0, 1, 0), closeTo(111195, 100));
    });
  });

  group('findNearestHotel', () {
    const near = Hotel(id: 'near', name: 'Near', latitude: 1.0, longitude: 1.0);
    const far = Hotel(id: 'far', name: 'Far', latitude: 2.0, longitude: 2.0);

    test('returns null for an empty list', () {
      expect(findNearestHotel(const [], 1.0, 1.0), isNull);
    });

    test('picks the closest hotel', () {
      final result = findNearestHotel(const [far, near], 1.001, 1.001);

      expect(result, isNotNull);
      expect(result!.hotel.id, 'near');
    });
  });

  group('NearestHotel.distanceText', () {
    const hotel = Hotel(id: 'h', name: 'H', latitude: 0, longitude: 0);

    test('shows metres under one kilometre', () {
      expect(const NearestHotel(hotel, 450).distanceText, '450 m');
    });

    test('shows kilometres from one kilometre', () {
      expect(const NearestHotel(hotel, 1500).distanceText, '1.5 km');
    });
  });
}
