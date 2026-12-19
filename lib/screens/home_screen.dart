import 'package:flutter/material.dart';
import '../models/study_spot.dart';
import '../services/firestore_service.dart';

// Helper function with optional positional parameters
var tagChip = ([
  String label = "Wi-Fi",
  IconData icon = Icons.wifi,
  Color cl = const Color(0xFFF2B552),
]) {
  return Padding(
    padding: const EdgeInsets.only(right: 12.0),
    child: Column(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: const Color(0xFF141016),
            borderRadius: const BorderRadius.all(Radius.circular(4)),
            border: Border.all(color: cl, width: 2),
          ),
          child: Icon(icon, color: cl, size: 24),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF2E4C9),
          ),
        ),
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
    {"title": "Cafe", "icon": Icons.local_cafe_rounded, "color": const Color(0xFFF2B552)},
    {"title": "Library", "icon": Icons.menu_book_rounded, "color": const Color(0xFF6B8F6B)},
    {"title": "Co-Work", "icon": Icons.groups_rounded, "color": const Color(0xFFD96B43)},
    {"title": "Rooftop", "icon": Icons.nights_stay_rounded, "color": const Color(0xFFE8C170)},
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
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;

    String featuredTitle =
        spots.isNotEmpty ? spots[0].name : "Welcome, ${widget.name}";
    String featuredSubtitle = spots.isNotEmpty
        ? "${spots[0].category} · ${spots[0].getVibe()}"
        : "Add your first study spot in Manage";

    return Scaffold(
      appBar: AppBar(
        title: const Text("SpotNote"),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        actions: [
          IconButton(
            onPressed: loadSpots,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAddTap,
        icon: const Icon(Icons.add_rounded),
        label: const Text("Add Spot"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lamplight Hero Stack Banner
              Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 152,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF292024), Color(0xFF3E2720)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.all(Radius.circular(4)),
                      border: Border.all(color: cs.primary, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: cs.primary.withAlpha(38),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 16,
                    top: 16,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLowest,
                        borderRadius: const BorderRadius.all(Radius.circular(4)),
                        border: Border.all(color: cs.outline, width: 2),
                      ),
                      child: Icon(
                        Icons.favorite_rounded,
                        color: cs.tertiary,
                        size: 18,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLowest,
                        borderRadius: const BorderRadius.all(Radius.circular(4)),
                        border: Border.all(color: cs.primary, width: 1.5),
                      ),
                      child: Text(
                        "${spots.length} saved spots",
                        style: tt.labelLarge?.copyWith(
                          color: cs.primary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    bottom: 18,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          featuredTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.headlineSmall?.copyWith(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          featuredSubtitle,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text("Quick Filters", style: tt.titleLarge),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    tagChip("Wi-Fi", Icons.wifi_rounded, const Color(0xFF6B8F6B)),
                    tagChip("Outlets", Icons.power_rounded, const Color(0xFFF2B552)),
                    tagChip("Quiet", Icons.volume_off_rounded, const Color(0xFFE8C170)),
                    tagChip("Cafe", Icons.local_cafe_rounded, const Color(0xFFD96B43)),
                    tagChip("Library", Icons.menu_book_rounded, const Color(0xFF88A99A)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text("All Study Spots", style: tt.titleLarge),
              const SizedBox(height: 10),
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (errorMessage != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      errorMessage!,
                      style: TextStyle(color: cs.error),
                    ),
                  ),
                )
              else if (spots.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Center(
                      child: Text(
                        "No spots yet. Open the Manage tab to add or seed spots.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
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
                        leading: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLowest,
                            borderRadius: const BorderRadius.all(Radius.circular(4)),
                            border: Border.all(color: cs.outline, width: 2),
                          ),
                          child: Text(
                            "${index + 1}",
                            style: tt.titleMedium?.copyWith(color: cs.primary),
                          ),
                        ),
                        title: Text(spot.name, style: tt.titleMedium),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "${spot.category} · ${spot.getVibe()}",
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerLowest,
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(4)),
                                border: Border.all(color: cs.primary, width: 1.5),
                              ),
                              child: Text(
                                "★ ${spot.rating.toStringAsFixed(1)}",
                                style: tt.labelLarge?.copyWith(
                                  fontSize: 12,
                                  color: cs.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Icon(
                              spot.hasOutlets
                                  ? Icons.power_rounded
                                  : Icons.battery_std_rounded,
                              size: 16,
                              color: spot.hasOutlets
                                  ? cs.secondary
                                  : cs.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 20),
              Text("Categories", style: tt.titleLarge),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.65,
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
    );
  }
}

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
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(title, style: tt.titleMedium),
        ],
      ),
    );
  }
}
