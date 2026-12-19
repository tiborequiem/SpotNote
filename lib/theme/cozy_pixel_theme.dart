import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData buildCozyPixelTheme() {
  const canvas = Color(0xFFF4ECD8);   // Warm parchment
  const surface = Color(0xFFFFFDF5);  // Cream note card
  const ink = Color(0xFF3B2C26);      // Deep espresso (text & borders)
  const primary = Color(0xFF5C8D5B);  // Cozy moss green
  const accent = Color(0xFFD97B48);   // Terracotta highlight
  const muted = Color(0xFF8C7B6B);    // Hint text / inactive icons

  const pixelRadius = BorderRadius.all(Radius.circular(4));
  const pixelBorder = BorderSide(color: ink, width: 2);

  final baseText = GoogleFonts.spaceMonoTextTheme().apply(
    bodyColor: ink,
    displayColor: ink,
  );

  final pixelDisplay = GoogleFonts.pixelifySansTextTheme(baseText).apply(
    bodyColor: ink,
    displayColor: ink,
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: canvas,
    splashFactory: NoSplash.splashFactory, // Removes glossy M3 water ripples
    colorScheme: const ColorScheme.light(
      primary: primary,
      onPrimary: surface,
      secondary: accent,
      onSecondary: surface,
      surface: surface,
      onSurface: ink,
      outline: ink,
    ),

    // Pixel headers + readable monospace body
    textTheme: baseText.copyWith(
      displayLarge: pixelDisplay.displayLarge,
      displayMedium: pixelDisplay.displayMedium,
      headlineLarge: pixelDisplay.headlineLarge,
      headlineMedium: pixelDisplay.headlineMedium,
      headlineSmall: pixelDisplay.headlineSmall,
      titleLarge: pixelDisplay.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: pixelDisplay.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: pixelDisplay.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.pixelifySans(
        color: ink,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      shape: const Border(bottom: pixelBorder),
    ),

    // Note: use `CardTheme(...)` instead of `CardThemeData(...)` on Flutter < 3.27
    cardTheme: const CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      shape: RoundedRectangleBorder(
        borderRadius: pixelRadius,
        side: pixelBorder,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: surface,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: GoogleFonts.pixelifySans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: pixelRadius,
          side: pixelBorder,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        backgroundColor: surface,
        side: pixelBorder,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: GoogleFonts.pixelifySans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        shape: const RoundedRectangleBorder(borderRadius: pixelRadius),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      hintStyle: const TextStyle(color: muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: const OutlineInputBorder(
        borderRadius: pixelRadius,
        borderSide: pixelBorder,
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: pixelRadius,
        borderSide: BorderSide(color: accent, width: 2.5),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: pixelRadius,
        borderSide: BorderSide(color: Color(0xFFC04A3A), width: 2),
      ),
    ),

    // Covers Material 2 BottomNavigationBar
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: surface,
      selectedItemColor: primary,
      unselectedItemColor: muted,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: GoogleFonts.pixelifySans(fontWeight: FontWeight.w700),
      unselectedLabelStyle: GoogleFonts.pixelifySans(),
    ),

    // Covers Material 3 NavigationBar (in case BottomNavBar uses it)
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      elevation: 0,
      indicatorColor: const Color(0xFFDCE6D5),
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: pixelRadius,
        side: pixelBorder,
      ),
      labelTextStyle: WidgetStatePropertyAll(
        GoogleFonts.pixelifySans(fontSize: 13, fontWeight: FontWeight.w700, color: ink),
      ),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: pixelRadius,
        side: pixelBorder,
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: ink,
      thickness: 2,
      space: 24,
    ),
  );
}
