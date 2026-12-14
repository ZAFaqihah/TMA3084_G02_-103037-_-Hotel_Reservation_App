import 'package:flutter/material.dart';

import 'hotel.dart';
import 'room_type.dart';

/// Botanical pastel palette from the color swatch reference.
class BotanicalColors {
  static const Color sorbetStem = Color(0xFFC2DC80); // Soft botanical green
  static const Color petalGlaze = Color(0xFFEA9CAF); // Pastel rose pink
  static const Color dustyOrchid = Color(0xFFD56989); // Primary berry pink
  static const Color powderedLilacGrey = Color(0xFFF3EEF1); // Soft neutral bg
  static const Color inkDark = Color(0xFF241C20); // High-contrast charcoal plum
  static const Color inkMuted = Color(0xFF6E6268); // Muted plum-grey subtitle
}

ThemeData buildBotanicalTheme() {
  const baseScheme = ColorScheme.light(
    primary: BotanicalColors.dustyOrchid,
    onPrimary: Colors.white,
    primaryContainer: BotanicalColors.petalGlaze,
    onPrimaryContainer: BotanicalColors.inkDark,
    secondary: BotanicalColors.sorbetStem,
    onSecondary: BotanicalColors.inkDark,
    secondaryContainer: BotanicalColors.sorbetStem,
    onSecondaryContainer: BotanicalColors.inkDark,
    tertiary: BotanicalColors.petalGlaze,
    onTertiary: BotanicalColors.inkDark,
    surface: Colors.white,
    onSurface: BotanicalColors.inkDark,
    onSurfaceVariant: BotanicalColors.inkMuted,
    outline: BotanicalColors.petalGlaze,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: baseScheme,
    scaffoldBackgroundColor: BotanicalColors.powderedLilacGrey,
    appBarTheme: const AppBarTheme(
      backgroundColor: BotanicalColors.powderedLilacGrey,
      foregroundColor: BotanicalColors.inkDark,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: BotanicalColors.inkDark,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: BotanicalColors.petalGlaze.withValues(alpha: 0.45),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BotanicalColors.dustyOrchid,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: BotanicalColors.inkDark,
        backgroundColor: Colors.white,
        side: const BorderSide(color: BotanicalColors.petalGlaze),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(color: BotanicalColors.inkMuted),
      prefixIconColor: BotanicalColors.dustyOrchid,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: BotanicalColors.petalGlaze),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: BotanicalColors.petalGlaze.withValues(alpha: 0.7),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: BotanicalColors.dustyOrchid,
          width: 1.8,
        ),
      ),
    ),
  );
}

/// Visual presentation helper for a Hotel / Room item using bundled assets.
class RoomVisualInfo {
  const RoomVisualInfo({
    required this.heroAsset,
    required this.galleryAssets,
    required this.nightlyPrice,
    required this.rating,
    required this.tag,
    required this.recommendedPreference,
  });

  final String heroAsset;
  final List<String> galleryAssets;
  final int nightlyPrice;
  final String rating;
  final String tag;
  final RoomPreference recommendedPreference;

  static RoomVisualInfo forHotel(Hotel hotel, int index) {
    const allImages = [
      'assets/image/double.jpg',
      'assets/image/family.jpg',
      'assets/image/solo.jpg',
      'assets/image/dashboard.jpg',
    ];
    switch (hotel.iconKey) {
      case 'beach':
      case 'pool':
        return const RoomVisualInfo(
          heroAsset: 'assets/image/family.jpg',
          galleryAssets: [
            'assets/image/family.jpg',
            'assets/image/double.jpg',
            'assets/image/dashboard.jpg',
            'assets/image/solo.jpg',
          ],
          nightlyPrice: 185,
          rating: '4.8',
          tag: 'Resort Suite',
          recommendedPreference: RoomPreference.family,
        );
      case 'spa':
      case 'restaurant':
        return const RoomVisualInfo(
          heroAsset: 'assets/image/double.jpg',
          galleryAssets: [
            'assets/image/double.jpg',
            'assets/image/solo.jpg',
            'assets/image/family.jpg',
            'assets/image/dashboard.jpg',
          ],
          nightlyPrice: 145,
          rating: '4.7',
          tag: 'Save 15%',
          recommendedPreference: RoomPreference.double,
        );
      default:
        final rotated = [
          allImages[index % allImages.length],
          allImages[(index + 1) % allImages.length],
          allImages[(index + 2) % allImages.length],
          allImages[(index + 3) % allImages.length],
        ];
        final prefs = [
          RoomPreference.double,
          RoomPreference.family,
          RoomPreference.single,
        ];
        return RoomVisualInfo(
          heroAsset: rotated.first,
          galleryAssets: rotated,
          nightlyPrice: 110 + (index % 4) * 25,
          rating: (4.4 + (index % 5) * 0.1).toStringAsFixed(1),
          tag: index.isEven ? 'Available' : 'Save 10%',
          recommendedPreference: prefs[index % prefs.length],
        );
    }
  }
}
