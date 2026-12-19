import 'package:flutter/material.dart';
import '../models/study_spot.dart';

class SettingsScreen extends StatelessWidget {
  final String userEmail;

  const SettingsScreen({super.key, required this.userEmail});

  @override
  Widget build(BuildContext context) {
    double boostedRating = addRatingBonus(0.5)(4.2);

    List<String> placeLines = [];
    for (Place place in StudySpot.samplePlaces) {
      placeLines.add("${place.name}: ${place.getVibe()}");
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Settings"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.teal,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(userEmail),
                subtitle: Text(
                  "StudySpot objects created: ${StudySpot.totalSpots}",
                ),
              ),
            ),
            SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Spot Types (Polymorphism Demo)",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 6),
                    for (String line in placeLines) Text("- $line"),
                    SizedBox(height: 8),
                    Text(
                      "Bonus rating check: 4.2 + 0.5 = ${StudySpot.formatRating(rating: boostedRating)}",
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(Icons.logout),
              label: Text("Logout"),
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(Colors.black87),
                foregroundColor: WidgetStatePropertyAll(Colors.white),
                minimumSize: WidgetStatePropertyAll(Size(160, 44)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
