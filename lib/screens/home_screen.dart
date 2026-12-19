import 'package:flutter/material.dart';
import '../models/study_spot.dart';
import '../services/firestore_service.dart';

// Helper function with optional positional parameters (matches main.dart)
var tagChip = ([
  String label = "Wi-Fi",
  IconData icon = Icons.wifi,
  Color cl = Colors.teal,
]) {
  return Padding(
    padding: const EdgeInsets.only(right: 16.0),
    child: Column(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: cl,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 12)),
      ],
    ),
  );
};

class HomeScreen extends StatefulWidget {
  final String name;
  final VoidCallback? onAddTap;

  HomeScreen({super.key, required this.name, this.onAddTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _service = FirestoreService();
  List<StudySpot> spots = [];
  bool isLoading = true;
  String? errorMessage;

  final List<Map<String, dynamic>> categories = [
    {"title": "Cafe", "icon": Icons.local_cafe, "color": Colors.brown},
    {"title": "Library", "icon": Icons.menu_book, "color": Colors.teal},
    {"title": "Co-Work", "icon": Icons.groups, "color": Colors.blueGrey},
    {"title": "Rooftop", "icon": Icons.wb_sunny, "color": Colors.orange},
  ];

  @override
  void initState() {
    super.initState();
    loadSpots();
  }

  Future<void> loadSpots() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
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
        errorMessage = "Could not load spots. Check Firebase setup.";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String featuredTitle =
        spots.isNotEmpty ? spots[0].name : "Welcome, ${widget.name}";
    String featuredSubtitle = spots.isNotEmpty
        ? "${spots[0].category} - ${spots[0].getVibe()}"
        : "Add your first study spot in Manage";

    return Scaffold(
      appBar: AppBar(
        title: Text("SpotNote"),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios),
        ),
        actions: [
          IconButton(onPressed: loadSpots, icon: Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: widget.onAddTap,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        child: Icon(Icons.add),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.teal,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Icon(Icons.favorite, color: Colors.red),
                    ),
                    Positioned(
                      left: 16,
                      bottom: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            featuredTitle,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            featuredSubtitle,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      tagChip("Wi-Fi", Icons.wifi, Colors.teal),
                      tagChip("Outlets", Icons.power, Colors.blueGrey),
                      tagChip("Quiet", Icons.volume_off, Colors.black87),
                      tagChip("Cafe", Icons.local_cafe, Colors.brown),
                      tagChip("Library", Icons.menu_book, Colors.teal.shade800),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  "All Study Spots",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                if (isLoading)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      errorMessage!,
                      style: TextStyle(color: Colors.red),
                    ),
                  )
                else if (spots.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      "No spots yet. Open the Manage tab to add or seed spots.",
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: spots.length,
                    itemBuilder: (context, index) {
                      StudySpot spot = spots[index];
                      return Card(
                        child: ListTile(
                          leading: Text(
                            "${index + 1}",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          title: Text(spot.name),
                          subtitle: Text(
                            "${spot.category} - ${spot.getVibe()} - ${StudySpot.formatRating(rating: spot.rating)}",
                          ),
                          trailing: Icon(
                            spot.hasOutlets ? Icons.power : Icons.battery_std,
                            color: Colors.teal,
                          ),
                        ),
                      );
                    },
                  ),
                SizedBox(height: 20),
                Text(
                  "Categories",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.5,
                  ),
                  itemBuilder: (context, index) {
                    return CategoryCard(
                      title: categories[index]["title"],
                      icon: categories[index]["icon"],
                      color: categories[index]["color"],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Reusable custom StatelessWidget (mirrors Box in main.dart)
class CategoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const CategoryCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 36),
          SizedBox(height: 6),
          Text(title, style: TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
