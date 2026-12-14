import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/hotel.dart';
import 'package:lesson_08_widgets/hotel_repository.dart';
import 'package:lesson_08_widgets/hotels_page.dart';

void main() {
  test('Hotel.toMap and tryFromMap round trip', () {
    const h = Hotel(
      id: 'x',
      name: 'Grand',
      latitude: 1.5,
      longitude: 110.3,
      description: 'Nice',
      iconKey: 'pool',
    );
    final back = Hotel.tryFromMap('x', h.toMap())!;
    expect(back.name, 'Grand');
    expect(back.iconKey, 'pool');
    expect(back.description, 'Nice');
  });

  test('InMemoryHotelRepository save, update, delete', () async {
    final repo = InMemoryHotelRepository(const []);
    await repo.save(const Hotel(id: '', name: 'A', latitude: 1, longitude: 2));
    var list = await repo.watchHotels().first;
    expect(list.single.name, 'A');
    await repo.save(
      Hotel(id: list.single.id, name: 'B', latitude: 1, longitude: 2),
    );
    list = await repo.watchHotels().first;
    expect(list.single.name, 'B');
    await repo.delete(list.single.id);
    list = await repo.watchHotels().first;
    expect(list, isEmpty);
  });

  test('InMemoryReservationRepository stores bookings', () async {
    final repo = InMemoryReservationRepository();
    await repo.add(
      Reservation(
        guestName: 'Aina',
        phone: '0123456789',
        checkIn: DateTime(2026, 12, 20),
        guests: 2,
        roomType: 'double',
        breakfast: true,
      ),
    );
    expect(repo.saved.single.toMap()['guestName'], 'Aina');
  });

  testWidgets('hotels page lists, adds and deletes', (tester) async {
    final repo = InMemoryHotelRepository(const [
      Hotel(id: 'h1', name: 'Sample One', latitude: 1, longitude: 2),
    ]);
    await tester.pumpWidget(MaterialApp(home: HotelsPage(repository: repo)));
    await tester.pumpAndSettle();
    expect(find.text('Sample One'), findsOneWidget);

    await tester.tap(find.byTooltip('Add hotel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a title'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'New Inn',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Latitude'),
      '1.46',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Longitude'),
      '110.4',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('New Inn'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Sample One'));
    await tester.pumpAndSettle();
    expect(find.text('Sample One'), findsNothing);
  });
}
