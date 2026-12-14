import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/booking_form_page.dart';
import 'package:lesson_08_widgets/booking_confirmation_page.dart';

void main() {
  Widget buildTestWidget() {
    return const MaterialApp(home: BookingFormPage());
  }

  Finder nameField() => find.widgetWithText(TextFormField, 'Guest name');

  Finder phoneField() => find.widgetWithText(TextFormField, 'Phone number');

  Finder checkInDateField() =>
      find.widgetWithText(OutlinedButton, 'Choose check-in date');

  Finder policyCheckbox() =>
      find.widgetWithText(CheckboxListTile, 'I accept the hotel policy');

  Finder reserveButton() => find.widgetWithText(FilledButton, 'Reserve');

  Future<void> selectCheckInDate(WidgetTester tester) async {
    await tester.tap(checkInDateField());
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'AC1 shows errors for name, phone, check-in date, and policy when tapping reserve on empty form',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.ensureVisible(reserveButton());
      await tester.tap(reserveButton());
      await tester.pumpAndSettle();

      expect(find.text('Please enter your name'), findsOneWidget);
      expect(find.text('Please enter your phone number'), findsOneWidget);
      expect(find.textContaining('check-in', findRichText: true), findsWidgets);
      expect(find.textContaining('policy', findRichText: true), findsWidgets);
    },
  );

  testWidgets(
    'AC2 shows phone length error when phone has fewer than 10 or 11 digits on reserve',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(nameField(), 'Aina');
      await tester.enterText(phoneField(), '012345678');

      await selectCheckInDate(tester);

      await tester.ensureVisible(policyCheckbox());
      await tester.pumpAndSettle();

      await tester.tap(policyCheckbox());
      await tester.pumpAndSettle();

      await tester.ensureVisible(reserveButton());
      await tester.tap(reserveButton());
      await tester.pumpAndSettle();

      expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
    },
  );

  testWidgets(
    'AC3 shows name length error when name has fewer than 3 characters on reserve',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(nameField(), 'Al');
      await tester.enterText(phoneField(), '0123456789');

      await selectCheckInDate(tester);

      await tester.ensureVisible(policyCheckbox());
      await tester.pumpAndSettle();

      await tester.tap(policyCheckbox());
      await tester.pumpAndSettle();

      await tester.ensureVisible(reserveButton());
      await tester.tap(reserveButton());
      await tester.pumpAndSettle();

      final nameState = tester.state<FormFieldState<String>>(nameField());

      expect(nameState.errorText, isNotNull);
    },
  );

  testWidgets(
    'AC4 navigates to room list screen when all fields and policy are valid on reserve',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(nameField(), 'Aina');
      await tester.enterText(phoneField(), '0123456789');

      await selectCheckInDate(tester);

      await tester.ensureVisible(policyCheckbox());
      await tester.pumpAndSettle();

      await tester.tap(policyCheckbox());
      await tester.pumpAndSettle();

      await tester.ensureVisible(reserveButton());
      await tester.tap(reserveButton());
      await tester.pumpAndSettle();

      expect(find.byType(BookingConfirmationPage), findsOneWidget);
      expect(find.text('Booking Completed!'), findsOneWidget);
    },
  );

  testWidgets(
    'AC5 clears validation errors when valid values are entered for name, phone, check-in date, and policy',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.ensureVisible(reserveButton());
      await tester.tap(reserveButton());
      await tester.pumpAndSettle();

      expect(find.text('Please enter your name'), findsOneWidget);

      await tester.enterText(nameField(), 'Aina');
      await tester.pumpAndSettle();

      final nameState = tester.state<FormFieldState<String>>(nameField());

      expect(nameState.errorText, isNull);

      expect(find.text('Name must have at least 3 characters'), findsNothing);

      await tester.enterText(phoneField(), '0123456789');
      await tester.pumpAndSettle();

      expect(find.text('use 10 or 11 digits, numbers only'), findsNothing);

      await selectCheckInDate(tester);

      await tester.ensureVisible(policyCheckbox());
      await tester.pumpAndSettle();

      await tester.tap(policyCheckbox());
      await tester.pumpAndSettle();

      expect(find.text('Please accept the hotel policy'), findsNothing);

      expect(find.textContaining('check-in', findRichText: true), findsNothing);
    },
  );
}
