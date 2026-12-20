import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/study_spot.dart';
import '../widgets/pixel_art.dart';

class SettingsScreen extends StatelessWidget {
  final String userName;
  final String userEmail;

  const SettingsScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  void _confirmLogout(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Log Out?"),
        content: Text("Sign out of SpotNote as $userName?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                "/",
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
              side: BorderSide(color: cs.error, width: 2),
            ),
            child: const Text("Log Out"),
          ),
        ],
      ),
    );
  }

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
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Settings"),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const PixelBookshelfCatHeader(height: 108),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerLowest,
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(4),
                                    ),
                                    border:
                                        Border.all(color: cs.primary, width: 2),
                                  ),
                                  child: const PixelCatLogo(size: 42),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        userName,
                                        style: tt.titleLarge?.copyWith(
                                          color: cs.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        userEmail,
                                        style: tt.bodySmall?.copyWith(
                                          color: cs.onSurface,
                                        ),
                                      ),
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
                        ],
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
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  icon: Icon(Icons.logout_rounded, color: cs.error),
                  label: Text(
                    "Log Out",
                    style: TextStyle(color: cs.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: cs.error, width: 2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}