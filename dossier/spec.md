# spec.md: odnawianie sesji i widoczny wynik zapisu wpisu

- **Branch:** `feature/session-refresh-save-feedback`
- **Powiązane:** Krok 0 (obserwacja), Krok 1 (T5, T10), ADR-001, US1, US2.

## Kontekst
Access token wygasa po 30 min (`app/config.py:14`), aplikacja nie odnawia sesji, a przy błędzie API zapisuje wpis tylko lokalnie i nie informuje o tym użytkownika (`mood_repository.dart:26-36`, `add_mood_screen.dart:22-28`). W 21-dniowym badaniu oznacza to ryzyko cichej utraty wpisów.

## Zakres
1. `ApiClient`: po odpowiedzi 401 jedna próba odnowienia sesji i ponowienie żądania.
2. `AuthService.refreshTokens()`: wywołanie `POST /auth/refresh?refresh_token=…`, zapis nowej pary tokenów.
3. `MoodRepository.addMood` zwraca informację, czy serwer przyjął wpis.
4. `AddMoodScreen` czeka na wynik zapisu i pokazuje komunikat.

## Poza zakresem
Kolejka i ponowna wysyłka wpisów lokalnych (US6), polska wersja językowa (US4), przekierowanie do logowania w trakcie sesji, zmiana sposobu przekazywania refresh tokenu w API.

## Kryteria akceptacji
| ID | Kryterium | Jak weryfikujemy |
|---|---|---|
| AC1 | Gdy API zwraca 401, aplikacja raz wywołuje `POST /auth/refresh` z zapisanym refresh tokenem, zapisuje nową parę tokenów i ponawia oryginalne żądanie z nowym access tokenem. | `test/services/api_client_refresh_test.dart` „AC1…” |
| AC2 | Gdy serwer odrzuci odświeżenie, oba tokeny są usuwane (kolejne uruchomienie pokazuje logowanie), a żądanie kończy się `ApiException(401)`. Gdy odświeżenie nie powiedzie się z powodu braku sieci, tokeny zostają. | `api_client_refresh_test.dart` „AC2…” (2 testy) |
| AC3 | Po naciśnięciu „Save Entry” ekran zostaje otwarty, a przycisk jest zablokowany do czasu wyniku. Potem ekran się zamyka i pojawia się komunikat „Entry saved.” (serwer przyjął wpis) albo „Saved on this phone only. It was not sent to the study server.” (zapis tylko lokalny). | `test/screens/add_mood_feedback_test.dart`, `test/characterization/current_behavior_test.dart` |
| AC4 | Odnowienie sesji jest próbowane najwyżej raz na żądanie (brak pętli). | `api_client_refresh_test.dart` „ponowienie najwyżej raz…” |
| AC5 | Żaden wpis nie ginie: dla dowolnej oceny 1–10, notatki i wyniku API wpis trafia do lokalnej bazy, a `savedToServer` jest `true` wyłącznie przy sukcesie API. | `test/data/mood_repository_property_test.dart` (glados) |

## Reguły architektury
- **R1.** Ekrany (`lib/screens`) nie importują `api_client.dart` ani `database_helper.dart`; dostęp do danych tylko przez providery i repozytorium.
  Weryfikacja: `grep -rn "api_client\|database_helper" mood_tracker/lib/screens` → 0 wyników (sprawdzane też w CI).
- **R2.** Logika odnawiania sesji jest tylko w `lib/services` (`ApiClient`, `AuthService`); repozytorium i ekrany nie znają tokenów.
  Weryfikacja: `grep -rn "refresh" mood_tracker/lib/screens mood_tracker/lib/data mood_tracker/lib/providers` → 0 wyników.

## Testy wymagane przez kurs
- Characterization test przed zmianą: `test/characterization/current_behavior_test.dart` (commit `2227cee`, 5/5 na starym kodzie).
- Property-based: `test/data/mood_repository_property_test.dart` (glados).
- Mutation testing: `dossier/evidence/mutation_test.sh`, wynik `mutation_result.txt`.
