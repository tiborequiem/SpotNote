import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/bottom_nav_bar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SpotNoteApp());
}

ThemeData buildLamplightPixelTheme() {
  const Color twilightBg = Color(0xFF1A151C);
  const Color woodSurface = Color(0xFF292024);
  const Color recessedDark = Color(0xFF141016);
  const Color walnutBorder = Color(0xFF57423B);
  const Color lamplight = Color(0xFFF2B552);
  const Color lampRim = Color(0xFFFFDF8E);
  const Color plantSage = Color(0xFF6B8F6B);
  const Color emberOrange = Color(0xFFD96B43);
  const Color creamPaper = Color(0xFFF2E4C9);
  const Color mutedTaupe = Color(0xFFA38F82);
  const Color deepInk = Color(0xFF1A1412);

  const BorderRadius pixelRadius = BorderRadius.all(Radius.circular(4));
  const BorderSide woodBorder = BorderSide(color: walnutBorder, width: 2);
  const BorderSide lampBorder = BorderSide(color: lamplight, width: 2);

  final TextTheme monoBase = GoogleFonts.spaceMonoTextTheme(
    ThemeData.dark().textTheme,
  ).apply(
    bodyColor: creamPaper,
    displayColor: creamPaper,
  );

  final TextTheme pixelHeadings = GoogleFonts.pixelifySansTextTheme(
    monoBase,
  ).apply(
    bodyColor: creamPaper,
    displayColor: creamPaper,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: twilightBg,
    canvasColor: woodSurface,
    splashFactory: NoSplash.splashFactory,

    colorScheme: const ColorScheme.dark(
      primary: lamplight,
      onPrimary: deepInk,
      secondary: plantSage,
      onSecondary: deepInk,
      tertiary: emberOrange,
      onTertiary: deepInk,
      surface: woodSurface,
      onSurface: creamPaper,
      onSurfaceVariant: mutedTaupe,
      surfaceContainerLowest: recessedDark,
      outline: walnutBorder,
      error: emberOrange,
      onError: deepInk,
    ),

    textTheme: monoBase.copyWith(
      displayLarge: pixelHeadings.displayLarge,
      displayMedium: pixelHeadings.displayMedium,
      displaySmall: pixelHeadings.displaySmall,
      headlineLarge: pixelHeadings.headlineLarge,
      headlineMedium: pixelHeadings.headlineMedium,
      headlineSmall: pixelHeadings.headlineSmall,
      titleLarge: pixelHeadings.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: pixelHeadings.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      titleSmall: pixelHeadings.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: pixelHeadings.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    ),

    textSelectionTheme: TextSelectionThemeData(
      cursorColor: lamplight,
      selectionColor: lamplight.withAlpha(77),
      selectionHandleColor: lamplight,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: woodSurface,
      foregroundColor: creamPaper,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.pixelifySans(
        color: lamplight,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
      shape: const Border(bottom: woodBorder),
    ),

    cardTheme: const CardThemeData(
      color: woodSurface,
      elevation: 0,
      margin: EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: pixelRadius,
        side: woodBorder,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: lamplight,
        foregroundColor: deepInk,
        elevation: 0,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        textStyle: GoogleFonts.pixelifySans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: pixelRadius,
          side: BorderSide(color: lampRim, width: 2),
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: creamPaper,
        backgroundColor: recessedDark,
        side: woodBorder,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        textStyle: GoogleFonts.pixelifySans(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        shape: const RoundedRectangleBorder(borderRadius: pixelRadius),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: lamplight,
        textStyle: GoogleFonts.pixelifySans(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: recessedDark,
      hintStyle: const TextStyle(color: mutedTaupe, fontSize: 13),
      labelStyle: const TextStyle(color: mutedTaupe, fontSize: 13),
      floatingLabelStyle: GoogleFonts.pixelifySans(
        color: lamplight,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      prefixIconColor: mutedTaupe,
      suffixIconColor: mutedTaupe,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: const OutlineInputBorder(
        borderRadius: pixelRadius,
        borderSide: woodBorder,
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: pixelRadius,
        borderSide: woodBorder,
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: pixelRadius,
        borderSide: lampBorder,
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: pixelRadius,
        borderSide: BorderSide(color: emberOrange, width: 2),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: pixelRadius,
        borderSide: BorderSide(color: emberOrange, width: 2.5),
      ),
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: woodSurface,
      selectedItemColor: lamplight,
      unselectedItemColor: mutedTaupe,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: GoogleFonts.pixelifySans(
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
      unselectedLabelStyle: GoogleFonts.pixelifySans(fontSize: 12),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: lamplight,
      foregroundColor: deepInk,
      elevation: 0,
      extendedTextStyle: GoogleFonts.pixelifySans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: pixelRadius,
        side: BorderSide(color: lampRim, width: 2),
      ),
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return lamplight;
        return recessedDark;
      }),
      checkColor: const WidgetStatePropertyAll(deepInk),
      side: woodBorder,
      shape: const RoundedRectangleBorder(borderRadius: pixelRadius),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: woodSurface,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: pixelRadius,
        side: lampBorder,
      ),
      titleTextStyle: GoogleFonts.pixelifySans(
        color: lamplight,
        fontSize: 21,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: GoogleFonts.spaceMono(
        color: creamPaper,
        fontSize: 13,
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: woodSurface,
      contentTextStyle: GoogleFonts.spaceMono(
        color: creamPaper,
        fontSize: 12,
      ),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(
        borderRadius: pixelRadius,
        side: lampBorder,
      ),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: lamplight,
    ),

    dividerTheme: const DividerThemeData(
      color: walnutBorder,
      thickness: 2,
      space: 20,
    ),
  );
}

class SpotNoteApp extends StatelessWidget {
  const SpotNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "SpotNote",
      theme: buildLamplightPixelTheme(),
      initialRoute:
          FirebaseAuth.instance.currentUser != null ? "/nav" : "/",
      routes: {
        "/": (context) => const LoginScreen(),
        "/nav": (context) => const BottomNavBar(),
      },
    );
  }
}