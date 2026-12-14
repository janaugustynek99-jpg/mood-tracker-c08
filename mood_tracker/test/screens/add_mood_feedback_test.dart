// Testy zmiany z dossier/spec.md: AC3.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mood_tracker/data/mood_repository.dart';
import 'package:mood_tracker/models/mood_entry.dart';
import 'package:mood_tracker/providers/mood_provider.dart';
import 'package:mood_tracker/screens/add_mood_screen.dart';

class MockRepo extends Mock implements MoodRepository {}

Future<void> openAndSave(WidgetTester tester, MockRepo repo) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [moodProvider.overrideWith((ref) => MoodNotifier(repo))],
    child: MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AddMoodScreen())),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save Entry'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC3: wpis przyjęty przez serwer → ekran zamknięty i komunikat "Entry saved."',
      (tester) async {
    final repo = MockRepo();
    when(() => repo.addMood(any(), any())).thenAnswer(
        (_) async => AddMoodResult(MoodEntry(score: 5), savedToServer: true));

    await openAndSave(tester, repo);

    expect(find.byType(AddMoodScreen), findsNothing);
    expect(find.text(AddMoodScreen.savedMessage), findsOneWidget);
  });

  testWidgets('AC3: zapis tylko lokalny → komunikat, że wpis nie trafił na serwer',
      (tester) async {
    final repo = MockRepo();
    when(() => repo.addMood(any(), any())).thenAnswer(
        (_) async => AddMoodResult(MoodEntry(score: 5), savedToServer: false));

    await openAndSave(tester, repo);

    expect(find.byType(AddMoodScreen), findsNothing);
    expect(find.text(AddMoodScreen.localOnlyMessage), findsOneWidget);
  });
}
