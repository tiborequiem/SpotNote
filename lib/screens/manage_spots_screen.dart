import 'package:flutter/material.dart';
import '../models/study_spot.dart';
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
      showMessage("Saved ${newSpot.name} (${newSpot.id})");
      await loadSpots();
    } catch (e) {
      showMessage("Failed to save spot.");
    }
  }

  Future<void> seedSamples() async {
    try {
      await _service.addSampleSpots();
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
      showMessage("Updated ${spot.id} to $nextLevel crowd.");
      await loadSpots();
    } catch (e) {
      showMessage("Failed to update spot.");
    }
  }

  Future<void> deleteSpot(String id) async {
    try {
      await _service.deleteSpot(id);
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
    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Spots"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _idController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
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
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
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
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _ratingController,
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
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
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: selectedCategory,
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
                        SizedBox(width: 16),
                        Expanded(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: selectedCrowd,
                            items: ["Low", "Medium", "High"].map((level) {
                              return DropdownMenuItem(
                                value: level,
                                child: Text("Crowd: $level"),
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
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text("Has Wi-Fi"),
                      value: hasWifi,
                      onChanged: (val) {
                        setState(() {
                          hasWifi = val ?? false;
                        });
                      },
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text("Has Power Outlets"),
                      value: hasOutlets,
                      onChanged: (val) {
                        setState(() {
                          hasOutlets = val ?? false;
                        });
                      },
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: saveSpot,
                            style: ButtonStyle(
                              backgroundColor:
                                  WidgetStatePropertyAll(Colors.teal),
                              foregroundColor:
                                  WidgetStatePropertyAll(Colors.white),
                            ),
                            child: Text("Add Spot"),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: seedSamples,
                            child: Text("Seed 2 Samples"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              Text(
                "Saved Spots (Tap edit to cycle crowd level)",
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              if (isLoading)
                Center(child: CircularProgressIndicator())
              else if (spots.isEmpty)
                Text("No documents found in Firestore.")
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: spots.length,
                  itemBuilder: (context, index) {
                    StudySpot spot = spots[index];
                    return Card(
                      child: ListTile(
                        title: Text("${spot.name} (${spot.id})"),
                        subtitle: Text(
                          "${spot.category} | Rating: ${spot.rating} | Crowd: ${spot.crowdLevel}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => cycleCrowdLevel(spot),
                              icon: Icon(Icons.edit, color: Colors.teal),
                            ),
                            IconButton(
                              onPressed: () => deleteSpot(spot.id),
                              icon: Icon(Icons.delete, color: Colors.red),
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
