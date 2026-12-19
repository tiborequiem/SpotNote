import 'package:flutter/material.dart';
import '../models/study_spot.dart';
import '../services/firestore_service.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: Text("Top Picks (Rating > 4.0)"),
        centerTitle: true,
        actions: [
          IconButton(onPressed: loadTopSpots, icon: Icon(Icons.refresh)),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Text(
                    errorMessage!,
                    style: TextStyle(color: Colors.red),
                  ),
                )
              : topSpots.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          "No spots rated above 4.0 yet.",
                          textAlign: TextAlign.center,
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
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal,
                              child: Icon(Icons.star, color: Colors.white),
                            ),
                            title: Text(spot.name),
                            subtitle: Text(
                              "ID: ${spot.id} | ${spot.category} | ${spot.getVibe()}",
                            ),
                            trailing: Text(
                              StudySpot.formatRating(rating: spot.rating),
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
