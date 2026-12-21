import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'top_picks_screen.dart';
import 'manage_spots_screen.dart';
import 'settings_screen.dart';
import '../services/cozy_feedback_service.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int idx = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final Object? args = ModalRoute.of(context)?.settings.arguments;

    final User? currentUser = FirebaseAuth.instance.currentUser;
    String userName = (currentUser?.displayName?.trim().isNotEmpty ?? false)
        ? currentUser!.displayName!.trim()
        : (currentUser?.email?.split('@').first ?? "Student");
    String userEmail = currentUser?.email ?? "student@spotnote.app";

    if (args is Map) {
      final String? n = args["name"] as String?;
      final String? e = args["email"] as String?;
      if (n != null && n.trim().isNotEmpty) userName = n.trim();
      if (e != null && e.trim().isNotEmpty) userEmail = e.trim();
    } else if (args is String && args.trim().isNotEmpty) {
      userName = args.trim();
      userEmail = args.trim();
    }

    List<Widget> widgetOptions = <Widget>[
      HomeScreen(
        name: userName,
        onAddTap: () {
          CozyFeedbackService.instance.playPopOn();
          setState(() {
            idx = 2;
          });
        },
      ),
      const TopPicksScreen(),
      const ManageSpotsScreen(),
      SettingsScreen(userName: userName, userEmail: userEmail),
    ];

    return Scaffold(
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: cs.outline, width: 2),
          ),
        ),
        child: BottomNavigationBar(
          onTap: (index) {
            if (index != idx) {
              CozyFeedbackService.instance.playTick();
            }
            setState(() {
              idx = index;
            });
          },
          currentIndex: idx,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.star_outline_rounded),
              activeIcon: Icon(Icons.star_rounded),
              label: "Top Picks",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.edit_note_outlined),
              activeIcon: Icon(Icons.edit_note_rounded),
              label: "Manage",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings_rounded),
              label: "Settings",
            ),
          ],
        ),
      ),
      body: widgetOptions[idx],
    );
  }
}