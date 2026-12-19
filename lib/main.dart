import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';
import 'screens/bottom_nav_bar.dart';
import 'theme/cozy_pixel_theme.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SpotNoteApp());
}

class SpotNoteApp extends StatelessWidget {
  const SpotNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "SpotNote",
      theme: buildCozyPixelTheme(),
      initialRoute: "/",
      routes: {
        "/": (context) => LoginScreen(),
        "/nav": (context) => const BottomNavBar(),
      },
    );
  }
}
