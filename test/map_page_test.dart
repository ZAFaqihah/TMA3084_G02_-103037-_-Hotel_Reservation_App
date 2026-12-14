import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/hotel_repository.dart';
import 'package:lesson_08_widgets/location_service.dart';
import 'package:lesson_08_widgets/map_page.dart';

/// A fake location service: no GPS, no permission dialog.
class FakeLocationService implements LocationService {
  FakeLocationService(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> current() async => result;
}

Future<void> pumpMap(WidgetTester tester, LocationResult result) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: MapPage(
        repository: InMemoryHotelRepository(),
        locationService: FakeLocationService(result),
        loadTiles: false,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the map buttons with tooltips', (tester) async {
    await pumpMap(tester, const LocationResult.denied());

    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsOneWidget);
    expect(find.byTooltip('Rotate 45 degrees'), findsOneWidget);
    expect(find.byTooltip('Back to FCSIT'), findsOneWidget);
    expect(find.byTooltip('Locate me'), findsOneWidget);
  });

  testWidgets('the zoom and rotate buttons work without errors', (
    tester,
  ) async {
    await pumpMap(tester, const LocationResult.denied());

    await tester.tap(find.byTooltip('Zoom in'));
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.tap(find.byTooltip('Rotate 45 degrees'));
    await tester.tap(find.byTooltip('Back to FCSIT'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('Locate me shows the nearest hotel message', (tester) async {
    // A point a few metres from Sample Hotel 1.
    await pumpMap(tester, const LocationResult.granted(1.4651, 110.4277));

    await tester.tap(find.byTooltip('Locate me'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Nearest hotel: Sample Hotel 1'),
      findsOneWidget,
    );
  });

  testWidgets('shows a message when location permission is denied', (
    tester,
  ) async {
    await pumpMap(tester, const LocationResult.denied());

    await tester.tap(find.byTooltip('Locate me'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Location permission is denied'),
      findsOneWidget,
    );
  });

  testWidgets('shows a message when location is turned off', (tester) async {
    await pumpMap(tester, const LocationResult.serviceOff());

    await tester.tap(find.byTooltip('Locate me'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Location is turned off'), findsOneWidget);
  });

  testWidgets('the message can be dismissed', (tester) async {
    await pumpMap(tester, const LocationResult.denied());

    await tester.tap(find.byTooltip('Locate me'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dismiss'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Location permission is denied'), findsNothing);
  });
}
