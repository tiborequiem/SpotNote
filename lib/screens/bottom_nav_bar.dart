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
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            idx = index;
          });
        },
        currentIndex: idx,
        unselectedItemColor: Colors.black54,
        selectedItemColor: Colors.teal,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: "Top Picks"),
          BottomNavigationBarItem(icon: Icon(Icons.edit_note), label: "Manage"),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
      body: widgetOptions[idx],
    );
  }
}
