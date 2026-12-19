import 'package:flutter/material.dart';
import '../models/study_spot.dart';

class SettingsScreen extends StatelessWidget {
  final String userEmail;

  const SettingsScreen({super.key, required this.userEmail});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;

    double boostedRating = addRatingBonus(0.5)(4.2);

    List<String> placeLines = [];
    for (Place place in StudySpot.samplePlaces) {
      placeLines.add("${place.name}: ${place.getVibe()}");
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLowest,
                        borderRadius: const BorderRadius.all(Radius.circular(4)),
                        border: Border.all(color: cs.primary, width: 2),
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        color: cs.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(userEmail, style: tt.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            "StudySpot objects created: ${StudySpot.totalSpots}",
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Spot Types (Polymorphism Demo)",
                      style: tt.titleMedium?.copyWith(color: cs.primary),
                    ),
                    const SizedBox(height: 10),
                    for (String line in placeLines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.square,
                              size: 7,
                              color: cs.secondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(line, style: tt.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                    const Divider(),
                    Text(
                      "Bonus rating check: 4.2 + 0.5 = ${StudySpot.formatRating(rating: boostedRating)}",
                      style: tt.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(Icons.logout_rounded, color: cs.error),
              label: Text(
                "Logout",
                style: TextStyle(color: cs.error),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: cs.error, width: 2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
