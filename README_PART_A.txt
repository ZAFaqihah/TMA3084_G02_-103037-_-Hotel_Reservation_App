PART A files (on top of Part B). Copy everything into your project, keep folders.
Run first:
  flutter pub add firebase_core firebase_auth cloud_firestore firebase_ai firebase_app_check free_map geolocator
  flutter pub add --dev fake_cloud_firestore firebase_auth_mocks mocktail
  flutterfire configure        (creates lib/firebase_options.dart)
Then: flutter analyze ; flutter test ; flutter run --dart-define-from-file=env.json
