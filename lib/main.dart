import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'ai_service.dart';
import 'auth_service.dart';
import 'botanical_theme.dart';
import 'firebase_ai_service.dart';
import 'firebase_auth_service.dart';
import 'firebase_options.dart';
import 'firestore_repositories.dart';
import 'home_rooms_page.dart';
import 'hotel_repository.dart';
import 'startup_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    providerAndroid: const AndroidDebugProvider(),
    providerApple: const AppleDebugProvider(),
  );
  runApp(
    HotelApp(
      auth: FirebaseAuthService(),
      hotels: FirestoreHotelRepository(),
      reservations: FirestoreReservationRepository(),
      ai: FirebaseAiService(),
    ),
  );
}

class HotelApp extends StatelessWidget {
  const HotelApp({
    super.key,
    required this.auth,
    required this.hotels,
    required this.reservations,
    required this.ai,
  });

  final AuthService auth;
  final HotelRepository hotels;
  final ReservationRepository reservations;
  final AiService ai;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation App',
      debugShowCheckedModeBanner: false,
      theme: buildBotanicalTheme(),
      home: StreamBuilder<String?>(
        stream: auth.emailChanges,
        initialData: auth.currentEmail,
        builder: (context, snapshot) {
          if (snapshot.data == null) return StartupPage(auth: auth);
          return HomeRoomsPage(
            hotelRepository: hotels,
            reservations: reservations,
            ai: ai,
            auth: auth,
          );
        },
      ),
    );
  }
}
