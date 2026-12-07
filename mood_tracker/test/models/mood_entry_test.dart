import 'package:flutter_test/flutter_test.dart';
import 'package:mood_tracker/models/mood_entry.dart';

void main() {
  group('MoodEntry', () {
    test('constructor assigns a UUID when id is not given', () {
      final entry = MoodEntry(score: 4);
      expect(entry.id, isNotEmpty);
      expect(entry.id.length, greaterThan(8));
    });

    test('constructor assigns createdAt = now when not given', () {
      final before = DateTime.now();
      final entry = MoodEntry(score: 4);
      final after = DateTime.now();
      expect(
        entry.createdAt.isAfter(before.subtract(const Duration(seconds: 1))),
        isTrue,
      );
      expect(
        entry.createdAt.isBefore(after.add(const Duration(seconds: 1))),
        isTrue,
      );
    });

    test('copyWith returns a new instance with only specified fields changed',
        () {
      final original = MoodEntry(
        id: 'fixed-id',
        score: 3,
        note: 'original note',
        createdAt: DateTime(2026, 1, 1),
      );
      final updated = original.copyWith(score: 5);

      expect(updated.id, 'fixed-id');
      expect(updated.score, 5);
      expect(updated.note, 'original note');
      expect(updated.createdAt, DateTime(2026, 1, 1));
      expect(original.score, 3);
    });

    group('SQLite serialization (toMap / fromMap)', () {
      test('toMap produces a map with the expected keys', () {
        final entry = MoodEntry(
          id: 'sqlite-id',
          score: 4,
          note: 'feeling good',
          createdAt: DateTime.utc(2026, 2, 15, 10, 30),
        );

        final map = entry.toMap();

        expect(map['id'], 'sqlite-id');
        expect(map['score'], 4);
        expect(map['note'], 'feeling good');
        expect(map['created_at'], '2026-02-15T10:30:00.000Z');
      });

      test('toMap → fromMap round-trips losslessly', () {
        final original = MoodEntry(
          id: 'round-trip-id',
          score: 2,
          note: 'rough day',
          createdAt: DateTime.utc(2026, 3, 1),
        );

        final restored = MoodEntry.fromMap(original.toMap());

        expect(restored.id, original.id);
        expect(restored.score, original.score);
        expect(restored.note, original.note);
        expect(restored.createdAt, original.createdAt);
      });

      test('fromMap accepts a null note (column may be null in SQLite)', () {
        final map = {
          'id': 'no-note-id',
          'score': 3,
          'note': null,
          'created_at': '2026-03-01T00:00:00.000Z',
        };

        final entry = MoodEntry.fromMap(map);

        expect(entry.note, isNull);
      });
    });

    group('API serialization (toJson / fromJson)', () {
      test('toJson sends only score and note (server assigns id + created_at)',
          () {
        final entry = MoodEntry(score: 4, note: 'sent to server');

        final json = entry.toJson();

        expect(json.keys, containsAll(['score', 'note']));
        expect(json.containsKey('id'), isFalse);
        expect(json.containsKey('created_at'), isFalse);
        expect(json['score'], 4);
        expect(json['note'], 'sent to server');
      });

      test('fromJson parses int id from the server (autoincrement PK)', () {
        final apiResponse = {
          'id': 42,
          'score': 5,
          'note': 'from server',
          'created_at': '2026-02-26T14:30:00Z',
        };

        final entry = MoodEntry.fromJson(apiResponse);

        expect(entry.id, '42');
        expect(entry.score, 5);
        expect(entry.note, 'from server');
        expect(entry.createdAt, DateTime.utc(2026, 2, 26, 14, 30));
      });

      test('fromJson accepts null note', () {
        final json = {
          'id': 7,
          'score': 3,
          'note': null,
          'created_at': '2026-02-26T14:30:00Z',
        };

        final entry = MoodEntry.fromJson(json);

        expect(entry.note, isNull);
      });
    });
  });
}
