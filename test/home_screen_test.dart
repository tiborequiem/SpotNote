import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spot_note/models/study_spot.dart';
import 'package:spot_note/screens/home_screen.dart';

void main() {
  final spots = [
    StudySpot(
      id: 'quiet-cafe',
      name: 'Quiet Cafe',
      category: 'Cafe',
      rating: 4.5,
      crowdLevel: 'Low',
      hasWifi: true,
      hasOutlets: true,
    ),
    StudySpot(
      id: 'library',
      name: 'Campus Library',
      category: 'Library',
      rating: 4.2,
      crowdLevel: 'Low',
      hasWifi: false,
      hasOutlets: false,
    ),
    StudySpot(
      id: 'busy-cafe',
      name: 'Busy Cafe',
      category: 'Cafe',
      rating: 4.0,
      crowdLevel: 'High',
      hasWifi: true,
      hasOutlets: true,
    ),
  ];

  Future<void> pumpHomeScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(name: 'Tester', spotLoader: () async => spots),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('quick filters combine, toggle, and clear', (tester) async {
    await pumpHomeScreen(tester);

    await tester.tap(find.text('Wi-Fi'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Filtered Spots (2)'), findsOneWidget);
    expect(find.text('Campus Library'), findsNothing);

    await tester.tap(find.text('Quiet'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Filtered Spots (1)'), findsOneWidget);
    expect(find.text('Quiet Cafe'), findsOneWidget);
    expect(find.text('Busy Cafe'), findsNothing);

    await tester.tap(find.text('Wi-Fi'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Filtered Spots (2)'), findsOneWidget);
    expect(find.text('Campus Library'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('All Study Spots'), findsOneWidget);
    expect(find.text('Filtered Spots (2)'), findsNothing);
    expect(find.text('Busy Cafe'), findsOneWidget);
  });

  testWidgets('category filters can be selected and deselected', (
    tester,
  ) async {
    await pumpHomeScreen(tester);

    await tester.tap(find.text('Cafe').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Filtered Spots (2)'), findsOneWidget);
    expect(find.text('Campus Library'), findsNothing);

    await tester.tap(find.text('Cafe').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('All Study Spots'), findsOneWidget);
    expect(find.text('Campus Library'), findsOneWidget);

    final Finder libraryCategory = find.byType(CategoryCard).at(1);
    await tester.ensureVisible(libraryCategory);
    await tester.tap(libraryCategory);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Filtered Spots (1)'), findsOneWidget);
    expect(find.text('Campus Library'), findsOneWidget);
    expect(find.text('Quiet Cafe'), findsNothing);

    await tester.ensureVisible(libraryCategory);
    await tester.tap(libraryCategory);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('All Study Spots'), findsOneWidget);
    expect(find.text('Quiet Cafe'), findsOneWidget);
  });

  testWidgets('empty filter results offer a clear action', (tester) async {
    await pumpHomeScreen(tester);

    await tester.tap(find.text('Outlets'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Library').first);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Filtered Spots (0)'), findsOneWidget);
    expect(find.text('No spots match the selected filters.'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('All Study Spots'), findsOneWidget);
    expect(find.text('Campus Library'), findsOneWidget);
  });
}
