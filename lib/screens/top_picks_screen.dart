import 'package:flutter/material.dart';
import '../models/study_spot.dart';
import '../services/cozy_feedback_service.dart';
import '../services/firestore_service.dart';
import '../widgets/pixel_art.dart';

class TopPicksScreen extends StatefulWidget {
  const TopPicksScreen({super.key});

  @override
  State<TopPicksScreen> createState() => _TopPicksScreenState();
}

class _TopPicksScreenState extends State<TopPicksScreen> {
  final FirestoreService _service = FirestoreService();
  List<StudySpot> topSpots = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadTopSpots();
  }

  Future<void> loadTopSpots() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      List<StudySpot> data = await _service.getTopRatedSpots();
      if (!mounted) return;
      setState(() {
        topSpots = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = "Could not filter spots. Check Firebase setup.";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Top Picks"),
        actions: [
          IconButton(
            onPressed: () {
              CozyFeedbackService.instance.playTick();
              loadTopSpots();
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Text(
                    errorMessage!,
                    style: TextStyle(color: cs.error),
                  ),
                )
              : topSpots.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PixelIcon(
                              type: PixelIconType.star,
                              size: 54,
                              color: cs.onSurfaceVariant,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "No spots rated above 4.0 yet.",
                              style: tt.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: topSpots.length,
                      itemBuilder: (context, index) {
                        StudySpot spot = topSpots[index];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            leading: Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerLowest,
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(4)),
                                border: Border.all(
                                  color: cs.secondary,
                                  width: 2,
                                ),
                              ),
                              child: PixelIcon(
                                type: PixelIconType.star,
                                color: cs.secondary,
                                size: 24,
                              ),
                            ),
                            title: Text(spot.name, style: tt.titleMedium),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                "${spot.id} · ${spot.category} · ${spot.getVibe()}",
                                style: tt.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerLowest,
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(4)),
                                border: Border.all(
                                  color: cs.secondary,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                StudySpot.formatRating(rating: spot.rating),
                                style: tt.labelLarge?.copyWith(
                                  fontSize: 12,
                                  color: cs.secondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}