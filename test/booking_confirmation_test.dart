import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/booking_confirmation_page.dart';

void main() {
  testWidgets(
    'displays booking reference and copies it to clipboard with SnackBar',
    (tester) async {
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map<dynamic, dynamic>;
            copiedText = args['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BookingConfirmationPage(
            guestName: 'Aina',
            phoneNumber: '0123456789',
            bookingDate: '2026-12-20',
            guestCount: 2,
            roomType: 'Double',
            includeBreakfast: true,
          ),
        ),
      );

      expect(find.text('Booking Reference'), findsOneWidget);
      expect(find.text('BK-20261220-6789'), findsOneWidget);

      final copyButton = find.byTooltip('Copy booking reference');
      expect(copyButton, findsOneWidget);

      await tester.tap(copyButton);
      await tester.pumpAndSettle();

      expect(copiedText, 'BK-20261220-6789');
      expect(find.text('Booking reference copied!'), findsOneWidget);
    },
  );
}
