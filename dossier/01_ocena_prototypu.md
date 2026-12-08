# Krok 1: ocena przejętego prototypu

## Zakres analizy
Szczegółowo: **ekran dodawania wpisu** (`add_mood_screen.dart`) i **lista wpisów** (`home_screen.dart` + `mood_card.dart`), razem z warstwą danych, z której korzystają.
Poza zakresem: rejestracja, ekran statystyk, szczegóły i usuwanie wpisu, bo w badaniu kluczowy jest wyłącznie codzienny wpis i to, czy trafia do zespołu.

## Stan wyjściowy (dowód uruchomienia)
- `flutter analyze`: brak uwag. `flutter test`: 26 passed, 2 failed (oba golden testy `mood_card_golden_test.dart`, różnica 0,32% pikseli: wzorce wygenerowane na innym systemie; Linux, Flutter 3.35.7).
- API uruchomione z danymi syntetycznymi, scenariusze: `evidence/api_scenarios.md`.

## Tabela twierdzeń agenta AI
Twierdzenia sformułował agent (Claude Code) podczas przeglądu kodu, a potem sam je sprawdził. **Kolumnę „Potwierdzone przez autora” wypełnia Jan.**

| # | Twierdzenie agenta | Sposób sprawdzenia | Dowód | Status (agent) | Potwierdzone przez autora |
|---|---|---|---|---|---|
| T1 | Aplikacja przypomina uczestnikowi o codziennym wpisie. | Przegląd zależności i kodu. | `mood_tracker/pubspec.yaml`: brak pakietu powiadomień; brak kodu powiadomień w `lib/`. | fałszywe | `[ ]` |
| T2 | Interfejs jest dostępny po polsku. | Grep tekstów, zależności. | Teksty po angielsku, np. `add_mood_screen.dart:34,43,85`; brak `flutter_localizations` w `pubspec.yaml`. | fałszywe | `[ ]` |
| T3 | API pozwala na tylko jeden wpis dziennie. | Scenariusz S2. | `evidence/api_scenarios.md` S2: dwa wpisy → 201, 201; `mood_router.py:38-52` bez sprawdzania daty. | fałszywe | `[ ]` |
| T4 | Wpis zrobiony bez dostępu do serwera zostanie później wysłany. | Przegląd kodu repozytorium. | `mood_repository.dart:31-36` zapis tylko lokalny; brak kodu ponownej wysyłki w `lib/`. | fałszywe | `[ ]` |
| T5 | Aplikacja automatycznie odnawia sesję po wygaśnięciu tokenu. | Grep wywołań `/auth/refresh`, scenariusz S5, characterization test. | Brak wywołań w `lib/` (poza zapisem tokenu); S5: 401 po wygaśnięciu; test „[ZMIENIANE] 401 …” na commicie `2227cee`. | fałszywe | `[ ]` |
| T6 | Badacz może pobrać dane wszystkich uczestników przez API. | Lista endpointów OpenAPI (S1). | Brak endpointów admin/eksport; zapytania filtrowane po użytkowniku `mood_router.py:69,102`. | fałszywe | `[ ]` |
| T7 | Hasła są przechowywane jako hash. | Kod + baza. | `app/auth.py` (passlib, bcrypt); w bazie prefiks `$2b$` (S8). | prawdziwe | `[ ]` |
| T8 | Ocena jest ograniczona do 1–10 po stronie serwera. | Scenariusz S3. | `schemas.py` `Field(ge=1, le=10)`; S3: 11 → 422, 0 → 422. | prawdziwe | `[ ]` |
| T9 | Godzina wpisu jest wyświetlana w czasie lokalnym uczestnika poprawnie. | Odpowiedź API (S4) + test. | API zwraca czas UTC bez strefy; `mood_entry.dart:63` `DateTime.parse` traktuje go jako lokalny; test characterization „created_at bez strefy…”. | fałszywe (przesunięcie o 1–2 h w Polsce) | `[ ]` |
| T10 | Użytkownik dostaje potwierdzenie, że wpis został zapisany. | Kod + widget test. | `add_mood_screen.dart:22-28` `pop` bez `await` i bez komunikatu; test characterization „[ZMIENIANE] Save Entry…” na `2227cee`. | fałszywe | `[ ]` |
| T11 | Aplikacja jest przystosowana do dużych czcionek systemowych. | Przegląd kodu. | Brak kodu ograniczającego skalowanie; zachowanie przy dużej czcionce wymaga uruchomienia na urządzeniu. | niesprawdzalne bez urządzenia | 🟡 `[DO UZUPEŁNIENIA: sprawdź na emulatorze z czcionką 200%]` |
| T12 | Aplikacja ma przycisk wylogowania. | Grep `logout` w `lib/screens`. | Metoda `logout()` istnieje (`auth_provider.dart:44`), ale żaden ekran jej nie wywołuje. | fałszywe | `[ ]` |

## AGENTS.md
Plik `AGENTS.md` w katalogu głównym (commit `99b98ab` na branchu `dossier`): komendy uruchomienia i testów, zasady (dane syntetyczne, brak sekretów, branch + review człowieka, dowody, nieodgadywanie odpowiedzi klienta, ujawnianie AI), skrót architektury i zakres analizy.

## Propozycja wartości (value proposition)
**Dla** zespołu badawczego Barbary, **który** musi przez 21 dni zebrać codzienną ocenę nastroju od 30 seniorów bez codziennego wsparcia technicznego, **proponuję** sprawdzony sposób zbierania danych (aplikacja z kanałem awaryjnym), **który** daje pewność, że każdy wpis dotarł do zespołu, a brakujące dni widać od razu, **w odróżnieniu od** obecnego prototypu, który może po cichu zatrzymywać wpisy w telefonie, i od samego telefonu/papieru, które pochłaniają dziesiątki godzin pracy zespołu.

Korzyści do zweryfikowania z klientem: mniej utraconych dni pomiaru, przewidywalny nakład pracy zespołu, dane w jednym formacie.

## Alternatywne sposoby rozwiązania problemu
| Alternatywa | Plusy | Minusy |
|---|---|---|
| Codzienny telefon od badacza | działa dla każdego; brak technologii | 630 rozmów; wpływ rozmówcy na odpowiedź; koszt czasu zespołu |
| Papierowy dzienniczek (21 kart) | prosty; tani | dane dopiero po badaniu; wpisy „z pamięci”; przepisywanie |
| SMS z odpowiedzią liczbą (bramka SMS) | prawie każdy telefon; brak instalacji | koszt bramki i SMS; integracja; ograniczona treść |
| Gotowe narzędzie ankietowe / EMA (np. formularz z linkiem w SMS) | szybkie wdrożenie | licencja, RODO/hosting, nadal wymaga smartfona |
| Dostosowany prototyp Mood Tracker | dopasowany do badania; kod już jest | koszt dostosowania; wymaga smartfona i onboardingu |
| Wariant mieszany | nikt nie wypada z powodu technologii | dwa kanały danych do połączenia |

## Estymacja trzypunktowa (luki istotne dla briefu)
Godziny pracy deweloperskiej; **[założenie]** na podstawie przeglądu kodu, do korekty po rozmowie.

| Luka | O | M | P | PERT (O+4M+P)/6 |
|---|---|---|---|---|
| Odnawianie sesji + widoczny wynik zapisu (T5, T10) | 3 | 6 | 12 | 6,5 |
| Kolejka niewysłanych wpisów i ponowna wysyłka (T4) | 6 | 12 | 24 | 13 |
| Polska wersja językowa (T2) | 4 | 8 | 14 | 8,3 |
| Ekran wpisu przyjazny seniorom (duże przyciski zamiast suwaka, kontrast, czcionka) (T11) | 6 | 12 | 20 | 12,3 |
| Codzienne przypomnienie lokalne (T1) | 4 | 8 | 16 | 8,7 |
| Widok/eksport dla badacza (CSV z dniami bez wpisu) (T6) | 6 | 10 | 20 | 11 |
| Poprawne strefy czasowe (T9) | 2 | 4 | 8 | 4,3 |
| Testy z seniorami na danych syntetycznych, poprawki | 8 | 12 | 20 | 12,7 |
| Wdrożenie (serwer, HTTPS, dystrybucja aplikacji) i handover | 6 | 10 | 18 | 10,7 |
| **Razem** | **45** | **82** | **152** | **87,5** |

Przeliczenie na budżet: przy stawce **[założenie]** 90 zł/h netto PERT ≈ 7 900 zł, czyli tuż przy limicie 8 000 zł. Wniosek: nie da się zrobić wszystkiego; zakres trzeba zawęzić (zob. Krok 2, warianty).

## Dziennik pracy z agentem
Pierwszy wpis: `agent_log.csv`, wiersz 1.
