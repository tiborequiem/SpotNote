# AGENTS.md

This document provides essential information for working on the SpotNote codebase.

## Project Overview

SpotNote is a cross-platform Flutter application (Web, Android, iOS, macOS, Windows) that uses Firebase/Firestore for data storage.

## Architecture

*   **Entrypoint:** `lib/main.dart` (Firebase initialization, Theme, Routes)
*   **State Management:** Minimal/standard Flutter state patterns.
*   **Data Model:** `lib/models/study_spot.dart` uses polymorphism for different types of spots.
*   **Data Service:** `lib/services/firestore_service.dart` (CRUD operations).
*   **Theme:** `lib/theme/cozy_pixel_theme.dart` defines a custom "cozy parchment" theme.

## Essential Commands

### Development
*   **Fetch Dependencies:** `flutter pub get`
*   **Run Web:** `flutter run -d chrome`
*   **Run Android:** `flutter run` (Ensure emulator is running)

### Quality
*   **Analyze Code:** `flutter analyze lib/`
*   **Run Tests:** `flutter test test/widget_test.dart`

## Gotchas & Guidelines

*   **Platform Support:** FlutterFire (`cloud_firestore`) does not support Linux desktop. Target Web, Android, iOS, macOS, or Windows.
*   **Architecture:** Maintain the folder structure defined in `README.md`.
*   **Models:** Polymorphism is a key pattern in `lib/models/study_spot.dart`.
*   **Styling:** Custom "pixel art" components are in `lib/widgets/pixel_art.dart` and theme in `lib/theme/cozy_pixel_theme.dart`.
