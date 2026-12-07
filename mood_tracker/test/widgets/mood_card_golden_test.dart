// Regenerate: flutter test --update-goldens test/widgets/mood_card_golden_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:mood_tracker/models/mood_entry.dart';
import 'package:mood_tracker/widgets/mood_card.dart';

void main() {
  setUpAll(() async {
    await loadAppFonts();
  });

  final fixedEntry = MoodEntry(
    id: 'fixed-id',
    score: 4,
    note: 'feeling great today',
    createdAt: DateTime(2026, 2, 15, 14, 30),
  );

  Widget wrap(Widget child) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: Center(
          child: SizedBox(width: 400, child: child),
        ),
      ),
    );
  }

  testWidgets('MoodCard golden — with note', (tester) async {
    await tester.pumpWidget(wrap(MoodCard(entry: fixedEntry)));
    await expectLater(
      find.byType(MoodCard),
      matchesGoldenFile('goldens/mood_card_with_note.png'),
    );
  });

  testWidgets('MoodCard golden — null note shows italic placeholder',
      (tester) async {
    final entryNoNote = fixedEntry.copyWith(note: null);
    await tester.pumpWidget(wrap(MoodCard(entry: entryNoNote)));
    await expectLater(
      find.byType(MoodCard),
      matchesGoldenFile('goldens/mood_card_no_note.png'),
    );
  });
}
