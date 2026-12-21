import 'package:flutter/material.dart';
import '../models/study_spot.dart';
import '../services/cozy_feedback_service.dart';
import '../services/firestore_service.dart';
import '../widgets/pixel_art.dart';
import '../widgets/pixel_press.dart';

enum _SpotSort { highest, name, defaultOrder }

const TextStyle _monoBase = TextStyle(
  fontFamily: 'monospace',
  fontFamilyFallback: ['Consolas', 'Courier New', 'monospace'],
);

String _formatSpotName(String raw) {
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) return 'Untitled Spot';
  return trimmed
      .split(RegExp(r'\s+'))
      .map(
        (word) => word.isEmpty
            ? ''
            : '${word[0].toUpperCase()}${word.substring(1)}',
      )
      .join(' ');
}

// Helper function with optional positional parameters
var tagChip = ([
  String label = "Wi-Fi",
  PixelIconType icon = PixelIconType.wifi,
  Color cl = const Color(0xFF749E75),
  bool isSelected = false,
  VoidCallback? onTap,
]) {
  return PixelPress(
    onTap: onTap,
    shadowColor: isSelected ? cl.withAlpha(110) : const Color(0xFF0C0A10),
    depth: 2.5,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? cl.withAlpha(32) : const Color(0xFF131117),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        border: Border.all(
          color: isSelected ? cl : cl.withAlpha(180),
          width: 2,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: cl.withAlpha(80),
                  blurRadius: 10,
                  spreadRadius: 0.5,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? cl : Colors.transparent,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
            ),
            child: PixelIcon(
              type: icon,
              color: isSelected ? const Color(0xFF131117) : cl,
              size: 22,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _monoBase.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected ? cl : const Color(0xFFEDE6DC),
            ),
          ),
        ],
      ),
    ),
  );
};

class HomeScreen extends StatefulWidget {
  final String name;
  final VoidCallback? onAddTap;

  const HomeScreen({super.key, required this.name, this.onAddTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _service = FirestoreService();
  List<StudySpot> spots = [];
  bool isLoading = true;
  String? errorMessage;

  final Set<String> _activeTags = {};
  String? _selectedCategory;
  _SpotSort _sortBy = _SpotSort.highest;

  bool get _hasActiveFilters =>
      _activeTags.isNotEmpty || _selectedCategory != null;

  final List<Map<String, Object>> categories = const [
    {
      "title": "Cafe",
      "icon": PixelIconType.cafe,
      "color": Color(0xFFDFA85A),
    },
    {
      "title": "Library",
      "icon": PixelIconType.library,
      "color": Color(0xFF749E75),
    },
    {
      "title": "Co-Work",
      "icon": PixelIconType.cowork,
      "color": Color(0xFFD47252),
    },
    {
      "title": "Rooftop",
      "icon": PixelIconType.rooftop,
      "color": Color(0xFF7294B2),
    },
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

  void _toggleTag(String tag) {
    final bool willEnable = !_activeTags.contains(tag);
    if (willEnable) {
      CozyFeedbackService.instance.playPopOn();
    } else {
      CozyFeedbackService.instance.playPopOff();
    }
    setState(() {
      if (willEnable) {
        _activeTags.add(tag);
      } else {
        _activeTags.remove(tag);
      }
    });
  }

  void _toggleCategory(String category) {
    final bool willEnable = _selectedCategory != category;
    if (willEnable) {
      CozyFeedbackService.instance.playPopOn();
    } else {
      CozyFeedbackService.instance.playPopOff();
    }
    setState(() {
      _selectedCategory = willEnable ? category : null;
    });
  }

  void _clearFilters() {
    CozyFeedbackService.instance.playPopOff();
    setState(() {
      _activeTags.clear();
      _selectedCategory = null;
    });
  }

  int _categoryCount(String category) {
    final String target = category.toLowerCase();
    return spots.where((s) => s.category.toLowerCase() == target).length;
  }

  Map<String, Object> _categoryMeta(String category) {
    final String target = category.toLowerCase();
    for (final cat in categories) {
      if ((cat["title"] as String).toLowerCase() == target) {
        return cat;
      }
    }
    return categories.first;
  }

  Color _crowdColor(String crowdLevel) {
    switch (crowdLevel.toLowerCase()) {
      case 'low':
        return const Color(0xFF749E75);
      case 'medium':
        return const Color(0xFFDFA85A);
      case 'high':
        return const Color(0xFFD47252);
      default:
        return const Color(0xFF7294B2);
    }
  }

  String _sortLabel(_SpotSort sort) {
    switch (sort) {
      case _SpotSort.highest:
        return 'Highest';
      case _SpotSort.name:
        return 'A–Z';
      case _SpotSort.defaultOrder:
        return 'Default';
    }
  }

  List<StudySpot> get _sortedAllSpots {
    final List<StudySpot> list = List<StudySpot>.from(spots);
    switch (_sortBy) {
      case _SpotSort.highest:
        list.sort((a, b) {
          final int byRating = b.rating.compareTo(a.rating);
          if (byRating != 0) return byRating;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
        break;
      case _SpotSort.name:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case _SpotSort.defaultOrder:
        break;
    }
    return list;
  }

  List<StudySpot> get _visibleSpots {
    final List<StudySpot> filtered = spots.where((spot) {
      if (_activeTags.contains("Wi-Fi") && !spot.hasWifi) return false;
      if (_activeTags.contains("Outlets") && !spot.hasOutlets) return false;
      if (_activeTags.contains("Quiet") &&
          spot.crowdLevel.toLowerCase() != "low") {
        return false;
      }
      if (_selectedCategory != null &&
          spot.category.toLowerCase() != _selectedCategory!.toLowerCase()) {
        return false;
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case _SpotSort.highest:
        filtered.sort((a, b) {
          final int byRating = b.rating.compareTo(a.rating);
          if (byRating != 0) return byRating;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
        break;
      case _SpotSort.name:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case _SpotSort.defaultOrder:
        break;
    }
    return filtered;
  }

  void _showSpotDetails(StudySpot spot) {
    CozyFeedbackService.instance.playTick();
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final Map<String, Object> meta = _categoryMeta(spot.category);
    final Color catColor = meta["color"] as Color;
    final PixelIconType catIcon = meta["icon"] as PixelIconType;
    final bool isRated = spot.rating > 0;
    final Color crowdClr = _crowdColor(spot.crowdLevel);
    final Color mutedText = cs.onSurface.withAlpha(195);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
              border: Border(
                top: BorderSide(color: cs.primary, width: 2),
                left: BorderSide(color: cs.primary, width: 2),
                right: BorderSide(color: cs.primary, width: 2),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: cs.outline,
                        borderRadius:
                            const BorderRadius.all(Radius.circular(2)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius:
                              const BorderRadius.all(Radius.circular(4)),
                          border: Border.all(color: catColor, width: 2),
                        ),
                        child: PixelIcon(
                          type: catIcon,
                          color: catColor,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatSpotName(spot.name),
                              style: tt.titleLarge?.copyWith(
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              spot.category,
                              style: _monoBase.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: catColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius:
                              const BorderRadius.all(Radius.circular(4)),
                          border: Border.all(
                            color: isRated ? cs.secondary : cs.outline,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          isRated
                              ? "★ ${spot.rating.toStringAsFixed(1)}"
                              : "New",
                          style: _monoBase.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isRated ? cs.secondary : mutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(color: cs.outline, height: 1),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _SpotDetailTile(
                          label: "Wi-Fi",
                          value: spot.hasWifi ? "Available" : "No Wi-Fi",
                          icon: PixelIconType.wifi,
                          accent: spot.hasWifi
                              ? const Color(0xFF749E75)
                              : cs.onSurface.withAlpha(110),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SpotDetailTile(
                          label: "Outlets",
                          value: spot.hasOutlets ? "Available" : "None",
                          icon: PixelIconType.outlets,
                          accent: spot.hasOutlets
                              ? const Color(0xFFDFA85A)
                              : cs.onSurface.withAlpha(110),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SpotDetailTile(
                          label: "Crowd",
                          value: spot.crowdLevel,
                          icon: PixelIconType.quiet,
                          accent: crowdClr,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLowest,
                      borderRadius:
                          const BorderRadius.all(Radius.circular(4)),
                      border: Border.all(color: cs.outline, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: cs.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Vibe: ",
                          style: _monoBase.copyWith(
                            fontSize: 12,
                            color: mutedText,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            spot.getVibe(),
                            style: _monoBase.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "To edit or remove this spot, open the Manage tab.",
                    textAlign: TextAlign.center,
                    style: _monoBase.copyWith(
                      fontSize: 11,
                      color: mutedText.withAlpha(170),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text("Close"),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final Color subtitleColor = cs.onSurface.withAlpha(195);

    final List<StudySpot> visibleSpots = _visibleSpots;
    final List<StudySpot> sortedAll = _sortedAllSpots;
    final String featuredSubtitle = sortedAll.isNotEmpty
        ? "Featured: ${_formatSpotName(sortedAll.first.name)} · ${sortedAll.first.getVibe()}"
        : "Add your first study spot in Manage";

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("SpotNote"),
        actions: [
          IconButton(
            onPressed: () {
              CozyFeedbackService.instance.playTick();
              loadSpots();
            },
            icon: const Icon(Icons.refresh_rounded),
            tooltip: "Refresh spots",
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAddTap,
        icon: const Icon(Icons.add_rounded),
        label: const Text("Add Spot"),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await loadSpots();
            CozyFeedbackService.instance.playPopOn();
          },
          color: cs.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Animated Pure-Code Pixel Study Desk Hero Banner
                Container(
                  width: double.infinity,
                  height: 186,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                    border: Border.all(color: cs.primary, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: cs.primary.withAlpha(45),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(2)),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const PixelStudyDeskBanner(),
                        Positioned(
                          left: 14,
                          top: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerLowest.withAlpha(225),
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(4)),
                              border: Border.all(color: cs.primary, width: 1.5),
                            ),
                            child: Text(
                              "${spots.length} saved ${spots.length == 1 ? 'spot' : 'spots'}",
                              style: _monoBase.copyWith(
                                color: cs.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 14,
                          bottom: 14,
                          right: 14,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                studyMoodGreeting(widget.name),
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
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _monoBase.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text("Quick Filters", style: tt.titleLarge),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: tagChip(
                        "Wi-Fi",
                        PixelIconType.wifi,
                        const Color(0xFF749E75),
                        _activeTags.contains("Wi-Fi"),
                        () => _toggleTag("Wi-Fi"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: tagChip(
                        "Outlets",
                        PixelIconType.outlets,
                        const Color(0xFFDFA85A),
                        _activeTags.contains("Outlets"),
                        () => _toggleTag("Outlets"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: tagChip(
                        "Quiet",
                        PixelIconType.quiet,
                        const Color(0xFF7294B2),
                        _activeTags.contains("Quiet"),
                        () => _toggleTag("Quiet"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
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
                    childAspectRatio: 2.35,
                  ),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final String title = cat["title"] as String;
                    return CategoryCard(
                      title: title,
                      icon: cat["icon"] as PixelIconType,
                      color: cat["color"] as Color,
                      count: _categoryCount(title),
                      isSelected: _selectedCategory == title,
                      onTap: () => _toggleCategory(title),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _hasActiveFilters
                            ? "Filtered (${visibleSpots.length})"
                            : "All Study Spots",
                        style: tt.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_hasActiveFilters) ...[
                      TextButton.icon(
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.close_rounded, size: 15),
                        label: const Text("Clear"),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    PopupMenuButton<_SpotSort>(
                      initialValue: _sortBy,
                      onSelected: (value) {
                        CozyFeedbackService.instance.playTick();
                        setState(() => _sortBy = value);
                      },
                      tooltip: "Sort spots",
                      color: cs.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(4)),
                        side: BorderSide(color: cs.outline, width: 1.5),
                      ),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: _SpotSort.highest,
                          child: Text(
                            "★ Highest rated",
                            style: _monoBase.copyWith(fontSize: 13),
                          ),
                        ),
                        PopupMenuItem(
                          value: _SpotSort.name,
                          child: Text(
                            "A–Z Name",
                            style: _monoBase.copyWith(fontSize: 13),
                          ),
                        ),
                        PopupMenuItem(
                          value: _SpotSort.defaultOrder,
                          child: Text(
                            "Default order",
                            style: _monoBase.copyWith(fontSize: 13),
                          ),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius:
                              const BorderRadius.all(Radius.circular(4)),
                          border: Border.all(color: cs.outline, width: 1.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.sort_rounded,
                              size: 15,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _sortLabel(_sortBy),
                              style: _monoBase.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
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
                          style: _monoBase.copyWith(
                            fontSize: 13,
                            color: subtitleColor,
                          ),
                        ),
                      ),
                    ),
                  )
                else if (visibleSpots.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Text(
                            "No spots match the selected filters.",
                            textAlign: TextAlign.center,
                            style: _monoBase.copyWith(
                              fontSize: 13,
                              color: subtitleColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _clearFilters,
                            child: const Text("Clear filters"),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visibleSpots.length,
                    itemBuilder: (context, index) {
                      final StudySpot spot = visibleSpots[index];
                      final bool isRated = spot.rating > 0;
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          onTap: () => _showSpotDetails(spot),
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
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(4)),
                              border: Border.all(color: cs.outline, width: 2),
                            ),
                            child: Text(
                              "${index + 1}",
                              style: _monoBase.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                          ),
                          title: Text(
                            _formatSpotName(spot.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.titleMedium,
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              "${spot.category} · ${spot.getVibe()}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _monoBase.copyWith(
                                fontSize: 12,
                                color: subtitleColor,
                              ),
                            ),
                          ),
                          trailing: Column(
                            mainAxisSize: MainAxisSize.min,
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
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(4),
                                  ),
                                  border: Border.all(
                                    color: isRated ? cs.secondary : cs.outline,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  isRated
                                      ? "★ ${spot.rating.toStringAsFixed(1)}"
                                      : "New",
                                  style: _monoBase.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        isRated ? cs.secondary : subtitleColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Tooltip(
                                    message: spot.hasWifi
                                        ? "Wi-Fi available"
                                        : "No Wi-Fi",
                                    child: Icon(
                                      spot.hasWifi
                                          ? Icons.wifi_rounded
                                          : Icons.wifi_off_rounded,
                                      size: 15,
                                      color: spot.hasWifi
                                          ? const Color(0xFF749E75)
                                          : cs.onSurface.withAlpha(85),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Tooltip(
                                    message: spot.hasOutlets
                                        ? "Outlets available"
                                        : "No outlets",
                                    child: Icon(
                                      spot.hasOutlets
                                          ? Icons.power_rounded
                                          : Icons.battery_std_rounded,
                                      size: 15,
                                      color: spot.hasOutlets
                                          ? const Color(0xFFDFA85A)
                                          : cs.onSurface.withAlpha(85),
                                    ),
                                  ),
                                ],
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
      ),
    );
  }
}

class _SpotDetailTile extends StatelessWidget {
  final String label;
  final String value;
  final PixelIconType icon;
  final Color accent;

  const _SpotDetailTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        border: Border.all(color: accent.withAlpha(190), width: 1.5),
      ),
      child: Column(
        children: [
          PixelIcon(type: icon, color: accent, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            style: _monoBase.copyWith(
              fontSize: 11,
              color: cs.onSurface.withAlpha(180),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _monoBase.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final String title;
  final PixelIconType icon;
  final Color color;
  final int count;
  final bool isSelected;
  final VoidCallback? onTap;

  const CategoryCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    this.count = 0,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final bool isEmpty = count == 0 && !isSelected;

    return PixelPress(
      onTap: onTap,
      shadowColor: isSelected ? color.withAlpha(95) : const Color(0xFF0C0A10),
      depth: 2.5,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withAlpha(30) : cs.surface,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          border: Border.all(
            color: isSelected ? color : cs.outline,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: isSelected ? color : cs.surfaceContainerLowest,
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                border: Border.all(
                  color: isEmpty ? color.withAlpha(130) : color,
                  width: 2,
                ),
              ),
              child: PixelIcon(
                type: icon,
                color: isSelected
                    ? cs.surfaceContainerLowest
                    : (isEmpty ? color.withAlpha(155) : color),
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.titleMedium?.copyWith(
                      color: isSelected
                          ? color
                          : (isEmpty ? cs.onSurface.withAlpha(175) : null),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "$count ${count == 1 ? 'spot' : 'spots'}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _monoBase.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? color.withAlpha(225)
                          : cs.onSurface.withAlpha(isEmpty ? 120 : 185),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
