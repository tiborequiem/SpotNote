import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/bottom_nav_bar.dart';
import 'services/cozy_feedback_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  CozyFeedbackService.instance.init();
  runApp(const SpotNoteApp());
}

ThemeData buildLamplightPixelTheme() {
  const Color twilightBg = Color(0xFF19161D);
  const Color woodSurface = Color(0xFF262127);
  const Color recessedDark = Color(0xFF131117);
  const Color walnutBorder = Color(0xFF4B4042);
  const Color plantSage = Color(0xFF749E75);
  const Color sageRim = Color(0xFF96BD96);
  const Color mutedAmber = Color(0xFFDFA85A);
  const Color emberOrange = Color(0xFFD47252);
  const Color creamPaper = Color(0xFFEDE6DC);
  const Color mutedTaupe = Color(0xFF9E938E);
  const Color deepInk = Color(0xFF161816);

  const BorderRadius pixelRadius = BorderRadius.all(Radius.circular(4));
  const BorderSide woodBorder = BorderSide(color: walnutBorder, width: 2);
  const BorderSide primaryBorder = BorderSide(color: plantSage, width: 2);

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
      primary: plantSage,
      onPrimary: deepInk,
      secondary: mutedAmber,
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
      cursorColor: plantSage,
      selectionColor: plantSage.withAlpha(77),
      selectionHandleColor: plantSage,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: woodSurface,
      foregroundColor: creamPaper,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.pixelifySans(
        color: plantSage,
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
        backgroundColor: plantSage,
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
          side: BorderSide(color: sageRim, width: 2),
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
        foregroundColor: plantSage,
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
        color: plantSage,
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
        borderSide: primaryBorder,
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
      selectedItemColor: plantSage,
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
      backgroundColor: plantSage,
      foregroundColor: deepInk,
      elevation: 0,
      extendedTextStyle: GoogleFonts.pixelifySans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: pixelRadius,
        side: BorderSide(color: sageRim, width: 2),
      ),
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return plantSage;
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
        side: primaryBorder,
      ),
      titleTextStyle: GoogleFonts.pixelifySans(
        color: plantSage,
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
        side: primaryBorder,
      ),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: plantSage,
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