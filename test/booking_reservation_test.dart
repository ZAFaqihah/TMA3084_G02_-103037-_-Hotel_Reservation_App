import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/booking_form_page.dart';
import 'package:lesson_08_widgets/hotel_repository.dart';
import 'package:lesson_08_widgets/booking_confirmation_page.dart';

void main() {
  testWidgets('a valid booking is saved to the reservation repository', (
    tester,
  ) async {
    final repo = InMemoryReservationRepository();
    await tester.pumpWidget(
      MaterialApp(home: BookingFormPage(reservations: repo)),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest name'),
      'Aina',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '0123456789',
    );
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Choose check-in date'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final box = find.widgetWithText(
      CheckboxListTile,
      'I accept the hotel policy',
    );
    await tester.ensureVisible(box);
    await tester.tap(box);
    await tester.pumpAndSettle();
    final reserve = find.widgetWithText(FilledButton, 'Reserve');
    await tester.ensureVisible(reserve);
    await tester.tap(reserve);
    await tester.pumpAndSettle();

    expect(repo.saved, hasLength(1));
    expect(repo.saved.single.guestName, 'Aina');
    expect(find.byType(BookingConfirmationPage), findsOneWidget);
    expect(find.text('Booking Completed!'), findsOneWidget);
  });
}
