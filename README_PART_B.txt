PART B OVERLAY - copy these files into your Hotel Reservation App project.
Keep the same folders. Overwrite when asked.

NEW files
  lib/hotel.dart               Hotel model, distance, nearest hotel
  lib/hotel_repository.dart    Where hotels come from (sample data for now)
  lib/location_service.dart    GPS + permission (real and fake-able)
  lib/map_page.dart            The map screen
  test/hotel_test.dart         Unit tests
  test/map_page_test.dart      Widget tests (fake GPS, no internet)
  env.example.json             Copy to env.json and put your MapTiler key in it

CHANGED files (compare before you overwrite)
  lib/booking_form_page.dart   Adds a map button in the AppBar
  android/app/src/main/AndroidManifest.xml   Adds internet + location permissions
  .gitignore                   Adds env.json and .env

THEN, in the project folder:
  flutter pub add free_map geolocator
  flutter analyze
  flutter test
  flutter run --dart-define-from-file=env.json
