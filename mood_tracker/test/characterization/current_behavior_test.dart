// Characterization tests: utrwalają zachowanie prototypu PRZED zmianą
// opisaną w dossier/spec.md. Testy oznaczone "[ZMIENIANE]" opisują zachowanie,
// które spec.md świadomie zmienia; po zmianie zostały zaktualizowane w osobnym
// commicie (historia git pokazuje obie wersje).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:mood_tracker/data/database_helper.dart';
import 'package:mood_tracker/data/mood_repository.dart';
import 'package:mood_tracker/models/mood_entry.dart';
import 'package:mood_tracker/providers/mood_provider.dart';
import 'package:mood_tracker/screens/add_mood_screen.dart';
import 'package:mood_tracker/services/api_client.dart';
import 'package:mood_tracker/services/auth_service.dart';
import 'package:mood_tracker/services/mood_api_service.dart';

class MockApi extends Mock implements MoodApiService {}

class MockDb extends Mock implements DatabaseHelper {}

class MockHttp extends Mock implements http.Client {}

class MockAuth extends Mock implements AuthService {}

class MockRepo extends Mock implements MoodRepository {}

class _FakeUri extends Fake implements Uri {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeUri());
    registerFallbackValue(<String, dynamic>{});
  });

  group('MoodRepository.addMood', () {
    late MockApi api;
    late MockDb db;
    late MoodRepository repo;

    setUp(() {
      api = MockApi();
      db = MockDb();
      repo = MoodRepository(dbHelper: db, apiService: api);
      when(() => db.insertMood(any())).thenAnswer((_) async {});
    });

    test('błąd API (401) → wpis zapisany tylko lokalnie, bez wyjątku', () async {
      when(() => api.createMood(any(), any()))
          .thenThrow(ApiException('POST /moods failed', statusCode: 401));

      final entry = await repo.addMood(3, null);

      expect(entry.score, 3);
      verify(() => db.insertMood(any())).called(1);
    });

    test('sukces API → wpis z id serwera zapisany też lokalnie', () async {
      when(() => api.createMood(any(), any())).thenAnswer((_) async =>
          MoodEntry(id: '42', score: 7, createdAt: DateTime.utc(2026, 10, 5)));

      final entry = await repo.addMood(7, null);

      expect(entry.id, '42');
      verify(() => db.insertMood(any())).called(1);
    });
  });

  group('ApiClient', () {
    test('[ZMIENIANE] odpowiedź 401 → ApiException(401), brak próby odświeżenia',
        () async {
      final client = MockHttp();
      final auth = MockAuth();
      when(() => auth.getAccessToken()).thenAnswer((_) async => 'expired');
      when(() => client.get(any(), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response('{"detail":"x"}', 401));

      final api = ApiClient(baseUrl: 'http://t', authService: auth, client: client);

      await expectLater(
        api.get('/moods'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );
      verifyNever(() => auth.getRefreshToken());
    });
  });

  group('MoodEntry.fromJson', () {
    test('created_at bez strefy czasowej (format API) jest traktowany jako czas lokalny',
        () {
      // API zwraca np. "2026-12-07T23:14:38.491219" (bez "Z"), zob. dossier.
      final e = MoodEntry.fromJson(
          {'id': 1, 'score': 5, 'note': null, 'created_at': '2026-12-07T23:14:38'});
      expect(e.createdAt.isUtc, isFalse);
      expect(e.createdAt.hour, 23);
    });
  });

  group('AddMoodScreen', () {
    testWidgets('[ZMIENIANE] "Save Entry" zamyka ekran natychmiast, bez komunikatu',
        (tester) async {
      final repo = MockRepo();
      when(() => repo.getAllMoods()).thenAnswer((_) async => []);
      // addMood nigdy się nie kończy: ekran i tak się zamyka.
      when(() => repo.addMood(any(), any()))
          .thenAnswer((_) => Completer<MoodEntry>().future);

      await tester.pumpWidget(ProviderScope(
        overrides: [moodProvider.overrideWith((ref) => MoodNotifier(repo))],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AddMoodScreen())),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Entry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(AddMoodScreen), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
