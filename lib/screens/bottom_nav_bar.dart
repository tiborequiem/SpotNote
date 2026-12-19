import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'top_picks_screen.dart';
import 'manage_spots_screen.dart';
import 'settings_screen.dart';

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
    final String userEmail =
        (ModalRoute.of(context)?.settings.arguments as String?) ?? "Student";

    List<Widget> widgetOptions = <Widget>[
      HomeScreen(
        name: userEmail,
        onAddTap: () {
          setState(() {
            idx = 2;
          });
        },
      ),
      const TopPicksScreen(),
      const ManageSpotsScreen(),
      SettingsScreen(userEmail: userEmail),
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
