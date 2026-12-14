import 'dart:async';

import 'hotel.dart';

/// Where the app gets its hotels from, and where it saves changes.
///
/// Screens depend on this class only. The app uses the Firestore version
/// (firestore_repositories.dart). Tests use the in-memory version, so no
/// internet or Firebase key is needed.
abstract class HotelRepository {
  Stream<List<Hotel>> watchHotels();

  /// Saves a new hotel (when [Hotel.id] is empty) or updates an existing one.
  Future<void> save(Hotel hotel);

  Future<void> delete(String id);
}

/// A saved booking. Stored in the Firestore `reservations` collection.
class Reservation {
  const Reservation({
    required this.guestName,
    required this.phone,
    required this.checkIn,
    required this.guests,
    required this.roomType,
    required this.breakfast,
    this.userEmail,
  });

  final String guestName;
  final String phone;
  final DateTime checkIn;
  final int guests;
  final String roomType;
  final bool breakfast;
  final String? userEmail;

  Map<String, dynamic> toMap() => {
        'guestName': guestName,
        'phone': phone,
        'checkIn': checkIn.toIso8601String(),
        'guests': guests,
        'roomType': roomType,
        'breakfast': breakfast,
        'userEmail': userEmail,
      };
}

abstract class ReservationRepository {
  Future<void> add(Reservation reservation);
}

/// Sample hotels near FCSIT, UNIMAS. These are made-up points for testing.
const sampleHotels = [
  Hotel(
    id: 'h1',
    name: 'Sample Hotel 1',
    latitude: 1.4650,
    longitude: 110.4280,
  ),
  Hotel(
    id: 'h2',
    name: 'Sample Hotel 2',
    latitude: 1.4590,
    longitude: 110.4340,
  ),
  Hotel(
    id: 'h3',
    name: 'Sample Hotel 3',
    latitude: 1.4720,
    longitude: 110.4200,
  ),
  Hotel(
    id: 'h4',
    name: 'Sample Hotel 4 (Kuching)',
    latitude: 1.5535,
    longitude: 110.3593,
  ),
];

/// Keeps hotels in memory. Used by tests and as the fallback before sign-in.
class InMemoryHotelRepository implements HotelRepository {
  InMemoryHotelRepository([List<Hotel> hotels = sampleHotels])
      : _hotels = List.of(hotels);

  final List<Hotel> _hotels;
  final _listeners = <void Function()>[];
  int _nextId = 1;

  @override
  Stream<List<Hotel>> watchHotels() async* {
    yield List.of(_hotels);
    final controller = _Changes(_listeners);
    yield* controller.stream(() => List.of(_hotels));
  }

  @override
  Future<void> save(Hotel hotel) async {
    if (hotel.id.isEmpty) {
      _hotels.add(Hotel(
        id: 'new${_nextId++}',
        name: hotel.name,
        latitude: hotel.latitude,
        longitude: hotel.longitude,
        description: hotel.description,
        iconKey: hotel.iconKey,
      ));
    } else {
      final i = _hotels.indexWhere((h) => h.id == hotel.id);
      if (i >= 0) _hotels[i] = hotel;
    }
    for (final f in List.of(_listeners)) {
      f();
    }
  }

  @override
  Future<void> delete(String id) async {
    _hotels.removeWhere((h) => h.id == id);
    for (final f in List.of(_listeners)) {
      f();
    }
  }
}

class _Changes {
  _Changes(this._listeners);
  final List<void Function()> _listeners;

  Stream<List<Hotel>> stream(List<Hotel> Function() read) {
    late void Function() listener;
    late final StreamController<List<Hotel>> c;
    c = StreamController<List<Hotel>>(
      onListen: () {
        listener = () => c.add(read());
        _listeners.add(listener);
      },
      onCancel: () => _listeners.remove(listener),
    );
    return c.stream;
  }
}

class InMemoryReservationRepository implements ReservationRepository {
  final List<Reservation> saved = [];

  @override
  Future<void> add(Reservation reservation) async => saved.add(reservation);
}
