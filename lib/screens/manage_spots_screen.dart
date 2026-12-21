import 'package:flutter/material.dart';
import '../models/study_spot.dart';
import '../services/cozy_feedback_service.dart';
import '../services/firestore_service.dart';

class ManageSpotsScreen extends StatefulWidget {
  const ManageSpotsScreen({super.key});

  @override
  State<ManageSpotsScreen> createState() => _ManageSpotsScreenState();
}

class _ManageSpotsScreenState extends State<ManageSpotsScreen> {
  final FirestoreService _service = FirestoreService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  TextEditingController _idController = TextEditingController();
  TextEditingController _nameController = TextEditingController();
  TextEditingController _ratingController = TextEditingController();

  String selectedCategory = "Cafe";
  String selectedCrowd = "Low";
  bool hasWifi = true;
  bool hasOutlets = true;

  List<StudySpot> spots = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSpots();
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  Future<void> loadSpots() async {
    setState(() {
      isLoading = true;
    });

    try {
      List<StudySpot> data = await _service.getAllSpots();
      if (!mounted) return;
      setState(() {
        spots = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      showMessage("Error loading Firestore data.");
    }
  }

  Future<void> saveSpot() async {
    if (!_formKey.currentState!.validate()) return;

    StudySpot newSpot = StudySpot(
      id: _idController.text.trim(),
      name: _nameController.text.trim(),
      category: selectedCategory,
      rating: double.parse(_ratingController.text.trim()),
      crowdLevel: selectedCrowd,
      hasWifi: hasWifi,
      hasOutlets: hasOutlets,
    );

    try {
      await _service.addSpot(newSpot);
      _idController.clear();
      _nameController.clear();
      _ratingController.clear();
      CozyFeedbackService.instance.playChime();
      showMessage("Saved ${newSpot.name} (${newSpot.id})");
      await loadSpots();
    } catch (e) {
      showMessage("Failed to save spot.");
    }
  }

  Future<void> seedSamples() async {
    try {
      await _service.addSampleSpots();
      CozyFeedbackService.instance.playChime();
      showMessage("Added spot_01 and spot_02.");
      await loadSpots();
    } catch (e) {
      showMessage("Failed to seed sample spots.");
    }
  }

  Future<void> cycleCrowdLevel(StudySpot spot) async {
    String nextLevel;
    switch (spot.crowdLevel) {
      case "Low":
        nextLevel = "Medium";
        break;
      case "Medium":
        nextLevel = "High";
        break;
      default:
        nextLevel = "Low";
    }

    try {
      await _service.updateCrowdLevel(spot.id, nextLevel);
      CozyFeedbackService.instance.playPopOn();
      showMessage("Updated ${spot.id} to $nextLevel crowd.");
      await loadSpots();
    } catch (e) {
      showMessage("Failed to update spot.");
    }
  }

  Future<void> deleteSpot(String id) async {
    try {
      await _service.deleteSpot(id);
      CozyFeedbackService.instance.playPopOff();
      showMessage("Deleted $id.");
      await loadSpots();
    } catch (e) {
      showMessage("Failed to delete spot.");
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Manage Spots"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Add New Spot",
                          style: tt.titleLarge?.copyWith(color: cs.primary),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _idController,
                          decoration: const InputDecoration(
                            labelText: "Custom Document ID",
                            hintText: "e.g. spot_03",
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Document ID is required";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: "Spot Name",
                            hintText: "e.g. Quiet Terrace Cafe",
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Name is required";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ratingController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: "Rating (0 - 5)",
                            hintText: "e.g. 4.5",
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Rating is required";
                            }
                            double? parsed = double.tryParse(value.trim());
                            if (parsed == null || parsed < 0 || parsed > 5) {
                              return "Enter a number between 0 and 5";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedCategory,
                                decoration: const InputDecoration(
                                  labelText: "Category",
                                ),
                                items: ["Cafe", "Library", "Co-Work", "Rooftop"]
                                    .map((cat) {
                                  return DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      selectedCategory = value;
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedCrowd,
                                decoration: const InputDecoration(
                                  labelText: "Crowd",
                                ),
                                items: ["Low", "Medium", "High"].map((level) {
                                  return DropdownMenuItem(
                                    value: level,
                                    child: Text(level),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      selectedCrowd = value;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text("Has Wi-Fi"),
                          value: hasWifi,
                          onChanged: (val) {
                            setState(() {
                              hasWifi = val ?? false;
                            });
                          },
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text("Has Power Outlets"),
                          value: hasOutlets,
                          onChanged: (val) {
                            setState(() {
                              hasOutlets = val ?? false;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: saveSpot,
                                child: const Text("Add Spot"),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: seedSamples,
                                child: const Text("Seed 2 Samples"),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text("Saved Spots", style: tt.titleLarge),
              const SizedBox(height: 4),
              Text(
                "Tap edit to cycle crowd level between Low, Medium, and High.",
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (spots.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text("No documents found in Firestore."),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: spots.length,
                  itemBuilder: (context, index) {
                    StudySpot spot = spots[index];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        title: Text(
                          "${spot.name} (${spot.id})",
                          style: tt.titleMedium,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "${spot.category} · ★ ${spot.rating} · Crowd: ${spot.crowdLevel}",
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => cycleCrowdLevel(spot),
                              style: IconButton.styleFrom(
                                backgroundColor: cs.surfaceContainerLowest,
                                foregroundColor: cs.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(4),
                                  ),
                                  side: BorderSide(color: cs.primary, width: 1.5),
                                ),
                              ),
                              icon: const Icon(Icons.edit_rounded, size: 18),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              onPressed: () => deleteSpot(spot.id),
                              style: IconButton.styleFrom(
                                backgroundColor: cs.surfaceContainerLowest,
                                foregroundColor: cs.error,
                                shape: RoundedRectangleBorder(
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(4),
                                  ),
                                  side: BorderSide(color: cs.error, width: 1.5),
                                ),
                              ),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}