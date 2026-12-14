// coverage:ignore-file
// Thin wrappers around Cloud Firestore. They are checked by running the app
// (and in the Firestore console), so they are left out of the coverage number.
import 'package:cloud_firestore/cloud_firestore.dart';

import 'hotel.dart';
import 'hotel_repository.dart';

class FirestoreHotelRepository implements HotelRepository {
  FirestoreHotelRepository([FirebaseFirestore? db])
      : _hotels = (db ?? FirebaseFirestore.instance).collection('hotels');

  final CollectionReference<Map<String, dynamic>> _hotels;

  @override
  Stream<List<Hotel>> watchHotels() => _hotels.snapshots().map(
        (snap) => snap.docs
            .map((d) => Hotel.tryFromMap(d.id, d.data()))
            .whereType<Hotel>()
            .toList(),
      );

  @override
  Future<void> save(Hotel hotel) => hotel.id.isEmpty
      ? _hotels.add(hotel.toMap())
      : _hotels.doc(hotel.id).set(hotel.toMap());

  @override
  Future<void> delete(String id) => _hotels.doc(id).delete();
}

class FirestoreReservationRepository implements ReservationRepository {
  FirestoreReservationRepository([FirebaseFirestore? db])
      : _col = (db ?? FirebaseFirestore.instance).collection('reservations');

  final CollectionReference<Map<String, dynamic>> _col;

  @override
  Future<void> add(Reservation reservation) async {
    await _col.add({
      ...reservation.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
