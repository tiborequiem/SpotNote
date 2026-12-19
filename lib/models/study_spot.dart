mixin WifiAvailable {
  bool hasWifi = true;
}

mixin PowerOutlets {
  bool hasOutlets = false;
}

abstract class Place {
  String? _name;
  String category;

  Place(this._name, {this.category = "Cafe"});

  String get name => _name ?? "Unnamed Spot";

  set name(String value) => _name = value;

  void printInfo() {
    print("$name is a $category");
  }

  String getVibe();
}

class StudySpot extends Place with WifiAvailable, PowerOutlets {
  static int totalSpots = 0;

  final String id;
  final double rating;
  String crowdLevel;

  StudySpot({
    required this.id,
    required String? name,
    String category = "Cafe",
    required this.rating,
    required this.crowdLevel,
    bool hasWifi = true,
    bool hasOutlets = false,
  }) : super(name, category: category) {
    this.hasWifi = hasWifi;
    this.hasOutlets = hasOutlets;
    totalSpots++;
  }

  @override
  String getVibe() {
    switch (crowdLevel) {
      case "Low":
        return "Quiet Focus";
      case "Medium":
        return "Moderate Buzz";
      default:
        return "Busy / Social";
    }
  }

  factory StudySpot.fromJson(Map<String, dynamic> json) {
    String id = json["id"] ?? "";
    String? name = json["name"];
    String category = json["category"] ?? "Cafe";
    num rawRating = json["rating"] ?? 0;
    double rating = rawRating.toDouble();
    String crowdLevel = json["crowdLevel"] ?? "Medium";
    bool hasWifi = json["hasWifi"] ?? true;
    bool hasOutlets = json["hasOutlets"] ?? false;

    return StudySpot(
      id: id,
      name: name,
      category: category,
      rating: rating,
      crowdLevel: crowdLevel,
      hasWifi: hasWifi,
      hasOutlets: hasOutlets,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "category": category,
      "rating": rating,
      "crowdLevel": crowdLevel,
      "hasWifi": hasWifi,
      "hasOutlets": hasOutlets,
    };
  }

  static String formatRating({double? rating}) {
    if (rating == null) {
      return "No rating";
    }
    return "${rating.toStringAsFixed(1)} / 5.0";
  }

  // Static sample list used on Settings to demonstrate polymorphism without bumping totalSpots per rebuild
  static final List<Place> samplePlaces = [
    StudySpot(
      id: "demo_1",
      name: "Corner Roast",
      category: "Cafe",
      rating: 4.6,
      crowdLevel: "Low",
    ),
    LibrarySpot("Central Reading Hall"),
  ];
}

class LibrarySpot extends Place {
  LibrarySpot(String? name) : super(name, category: "Library");

  @override
  String getVibe() {
    return "Silent Reading Zone";
  }
}

// Function returning a function (matches Dart Lab 1 bonus & Lab 2)
double Function(double) addRatingBonus(double bonus) {
  return (double rating) {
    double updated = rating + bonus;
    return updated > 5.0 ? 5.0 : updated;
  };
}
