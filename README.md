# SpotNote

A lightweight Flutter and Firebase mobile/web application for students and remote workers to log, rate, and compare quiet study and coffee spots (cafés, libraries, co-working spaces, and rooftops).

## Project Structure

```text
lib/
├── main.dart                      # App entrypoint, Firebase init, Lamplight Pixel theme & routes
├── firebase_options.dart          # Generated FlutterFire configuration (web, android, ios, macos, windows)
├── models/
│   └── study_spot.dart            # Place, StudySpot, LibrarySpot, mixins, factory fromJson & helpers
├── services/
│   └── firestore_service.dart     # Cloud Firestore CRUD (add, getAll, where rating > 4.0, update, delete)
├── theme/
│   └── cozy_pixel_theme.dart      # Alternate cozy parchment pixel theme definition
├── widgets/
│   └── pixel_art.dart             # Reusable pixel-art UI widgets
└── screens/
    ├── login_screen.dart          # Email/password validation form -> navigates to /nav
    ├── bottom_nav_bar.dart        # 4-tab navigation shell (Home, Top Picks, Manage, Settings)
    ├── home_screen.dart           # Featured banner, quick filter chips, spot list & categories grid
    ├── top_picks_screen.dart      # Filtered list of spots with rating > 4.0
    ├── manage_spots_screen.dart   # Add custom-ID spots, seed 2 samples, cycle crowd level, delete
    └── settings_screen.dart       # Account email, totalSpots counter, polymorphism demo & logout
```

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- A configured Firebase project with **Cloud Firestore** enabled (already wired via `lib/firebase_options.dart`)

> **Note:** FlutterFire (`cloud_firestore`) does not support Linux desktop natively. Run SpotNote on **Web**, **Android**, **iOS**, **macOS**, or **Windows**.

## Getting Started

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Run on Web (Chrome)**
   ```bash
   flutter run -d chrome
   ```
   Using a custom Chromium-based browser (e.g. Helium):
   ```bash
   CHROME_EXECUTABLE=/usr/bin/helium-browser flutter run -d chrome
   ```

3. **Run on Android Emulator**
   ```bash
   flutter emulators                                # list available emulators
   flutter emulators --launch Medium_Phone_API_37.0 # start emulator
   flutter run
   ```

## Static Analysis

```bash
flutter analyze lib/
```
