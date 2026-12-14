import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'ai_service.dart';
import 'auth_service.dart';
import 'booking_form_page.dart';
import 'firebase_ai_service.dart';
import 'firebase_auth_service.dart';
import 'firebase_options.dart'; // made by `flutterfire configure`
import 'firestore_repositories.dart';
import 'hotel_repository.dart';
import 'startup_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Debug provider while developing. Register the debug token printed in the
  // console under Firebase > App Check > Apps > Manage debug tokens.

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
    final scheme = ColorScheme.fromSeed(seedColor: Colors.pink);
    return MaterialApp(
      title: 'Hotel Reservation App',
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        // Lab 06 visual change 1: pink background for every screen.
        scaffoldBackgroundColor: const Color(0xFFFFE4EC),
        appBarTheme: AppBarTheme(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: scheme.onPrimary,
          ),
        ),
        // Lab 06 visual change 2: rounded, filled text fields.
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: StreamBuilder<String?>(
        stream: auth.emailChanges,
        initialData: auth.currentEmail,
        builder: (context, snapshot) {
          if (snapshot.data == null) return StartupPage(auth: auth);
          return BookingFormPage(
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
