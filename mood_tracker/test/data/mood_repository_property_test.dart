// Property-based tests (glados) dla zmienionego MoodRepository.addMood.
// Własność: dla dowolnej oceny 1..10, dowolnej notatki i dowolnego wyniku API
// wpis nigdy nie ginie (zawsze trafia do lokalnej bazy z tą samą oceną i notatką),
// a savedToServer == true wtedy i tylko wtedy, gdy API przyjęło wpis.
import 'package:glados/glados.dart';
import 'package:mocktail/mocktail.dart' as mt;
import 'package:mood_tracker/data/database_helper.dart';
import 'package:mood_tracker/data/mood_repository.dart';
import 'package:mood_tracker/models/mood_entry.dart';
import 'package:mood_tracker/services/api_client.dart';
import 'package:mood_tracker/services/mood_api_service.dart';

class MockApi extends mt.Mock implements MoodApiService {}

class MockDb extends mt.Mock implements DatabaseHelper {}

/// 0 = sukces, 1 = 401, 2 = 500, 3 = brak sieci (wyjątek bez statusu).
const outcomes = [0, 1, 2, 3];

/// Notatki z polskimi znakami i interpunkcją; pusty napis = brak notatki (null),
/// tak jak robi to AddMoodScreen.
final notes = any.stringOf('aąbcćdeęfghijklłmnńoóprsśtuwyzźżAĄĆĘŁŃÓŚŹŻ 0123456789.,!?-');
String? asNote(String s) => s.isEmpty ? null : s;

void main() {
  setUpAll(() => mt.registerFallbackValue(<String, dynamic>{}));

  Glados3(any.intInRange(1, 11), notes, any.choose(outcomes)).test(
      'addMood nigdy nie gubi wpisu i poprawnie raportuje savedToServer',
      (score, rawNote, outcome) async {
    final note = asNote(rawNote);
    final api = MockApi();
    final db = MockDb();
    final saved = <Map<String, dynamic>>[];
    mt.when(() => db.insertMood(mt.any())).thenAnswer((i) async {
      saved.add(i.positionalArguments.first as Map<String, dynamic>);
    });
    if (outcome == 0) {
      mt.when(() => api.createMood(score, note)).thenAnswer(
          (_) async => MoodEntry(id: '1', score: score, note: note));
    } else {
      mt.when(() => api.createMood(score, note)).thenThrow(outcome == 3
          ? ApiException('No internet connection.')
          : ApiException('POST /moods failed',
              statusCode: outcome == 1 ? 401 : 500));
    }

    final result =
        await MoodRepository(dbHelper: db, apiService: api).addMood(score, note);

    expect(saved, hasLength(1));
    expect(saved.single['score'], score);
    expect(saved.single['note'], note);
    expect(result.entry.score, score);
    expect(result.savedToServer, outcome == 0);
  });

  Glados2(any.intInRange(1, 11), notes).test(
      'MoodEntry: toMap/fromMap zachowuje ocenę, notatkę i datę',
      (score, rawNote) {
    final note = asNote(rawNote);
    final e = MoodEntry(score: score, note: note);
    final back = MoodEntry.fromMap(e.toMap());
    expect(back.id, e.id);
    expect(back.score, score);
    expect(back.note, note);
    expect(back.createdAt, e.createdAt);
  });
}
