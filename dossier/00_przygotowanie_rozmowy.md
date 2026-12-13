# Krok 0: przygotowanie do pierwszej rozmowy z klientem

Klient: Barbara, psycholożka, kierowniczka badania (scenariusz fikcyjny, dane syntetyczne).
Stan prototypu przed rozmową: uruchomione API (FastAPI) i testy aplikacji, zob. `evidence/`.

## 1. Decyzja (jedno zdanie)
Czy w 21-dniowym badaniu 30 osób w wieku 65+ mieszkających samodzielnie zbierać codzienną ocenę nastroju przez dostosowaną aplikację Mood Tracker, przez kanał bez aplikacji (telefon lub papier), czy w modelu mieszanym, tak aby nikt nie wypadł z badania z powodu obsługi telefonu, mieszcząc się w 8 000 zł netto jednorazowo i 250 zł miesięcznie?

## 2. Założenia przyjęte przed rozmową
| # | Założenie | Dlaczego ważne | Jak potwierdzić |
|---|---|---|---|
| Z1 | Uczestnicy używają własnych smartfonów (zespół nie wydaje urządzeń). | Decyduje o kosztach i wsparciu technicznym. | Pytanie P1 |
| Z2 | Kluczową zmienną jest jedna ocena liczbowa dziennie; notatka jest opcjonalna. | Upraszcza kanały alternatywne (telefon, papier). | Pytanie P4 |
| Z3 | Zespół chce widzieć brakujące wpisy w trakcie badania, nie dopiero po nim. | Wymaga niezawodnego wysyłania na serwer i wglądu badacza. | Pytanie P2 |
| Z4 | Interfejs musi być po polsku. | Aplikacja jest dziś tylko po angielsku (`add_mood_screen.dart:34,43,85`). | Pytanie P1 / rekrutacja |
| Z5 | Dane nie służą decyzjom klinicznym wobec uczestnika. | Wpływa na kwalifikację jako wyrób medyczny (Krok 2). | Pytanie P5 |
| Z6 | Skala 1–10 z prototypu nie jest narzucona przez protokół. | Protokół może wymagać innej skali. | Pytanie P5 |
| Z7 | Zespół ma ograniczony czas na kontakt z uczestnikami (brief: „nie może codziennie pomagać”). | Ogranicza wariant telefoniczny. | Pytanie P3 |

## 3. Pytania (od najważniejszego dla rekomendacji)
1. **P1. Ile osób z 30 ma smartfon, z którego korzysta co najmniej raz dziennie, i do czego go używa (rozmowy, SMS, WhatsApp, zdjęcia)?**
   Wpływ: jeśli większość nie korzysta, aplikacja staje się wariantem pobocznym, a podstawą jest telefon lub papier. Jeśli większość korzysta, opłaca się dostosować aplikację i zostawić kanał awaryjny dla reszty.
2. **P2. Po jakim czasie zespół musi wiedzieć, że ktoś nie zrobił wpisu: tego samego dnia, po 2 dniach, czy dopiero po badaniu?**
   Wpływ: szybka reakcja wymaga niezawodnego wysyłania wpisów i widoku dla badacza (API nie ma dziś żadnego endpointu dla badacza, zob. Krok 1, T6). Jeśli wystarczy po badaniu, prostszy wariant (papier + przepisanie) jest realny.
3. **P3. Ile godzin tygodniowo ktoś z zespołu może przeznaczyć na kontakt z uczestnikami (telefony, wsparcie)?**
   Wpływ: wariant „tylko telefon” to 630 rozmów w 21 dni (30 × 21). Przy mniej niż ok. 15 h tygodniowo jest niewykonalny.
4. **P4. Czy wpis musi być o określonej porze dnia i co, jeśli ktoś zrobi dwa wpisy w ciągu dnia albo żadnego?**
   Wpływ: dziś API przyjmuje dowolną liczbę wpisów dziennie (sprawdzone, Krok 1, T3), a godzina jest zapisywana w UTC bez oznaczenia strefy (T9). Od odpowiedzi zależy, czy trzeba to zmieniać.
5. **P5. Czy protokół lub komisja bioetyczna narzuca skalę oceny, sposób przechowywania danych albo reakcję na bardzo niski nastrój?**
   Wpływ: może wymusić zmianę skali, hosting w UE z umową powierzenia, DPIA, a przy wymogu reagowania klinicznego ponowną kwalifikację regulacyjną.

## 4. Obserwacja z analizy aplikacji
**Uczestnik, który był zalogowany dłużej niż 30 minut, może zobaczyć swój wpis na liście, choć wpis nie dotarł na serwer i zespół badawczy go nie zobaczy.**

Dowody:
- Token dostępu wygasa po 30 minutach: `mood-tracker-api/app/config.py:14`.
- API odrzuca wygasły token kodem 401: scenariusz `evidence/verify_api.sh` z `ACCESS_TOKEN_EXPIRE_MINUTES=1` (wynik w `evidence/api_scenarios.md`, sekcja S5).
- Aplikacja nigdy nie odnawia sesji: endpoint `/auth/refresh` istnieje (`app/routers/auth_router.py:79-99`), ale w `mood_tracker/lib` nie ma żadnego wywołania (refresh token jest tylko zapisywany, `lib/services/auth_service.dart:25-28`). `checkAuth` uznaje użytkownika za zalogowanego po samym istnieniu tokenu (`lib/providers/auth_provider.dart:11-18`).
- Przy dowolnym błędzie API wpis jest zapisywany tylko lokalnie, bez komunikatu i bez późniejszej synchronizacji: `lib/data/mood_repository.dart:26-36`.
- Ekran dodawania wpisu zamyka się od razu, bez czekania na wynik: `lib/screens/add_mood_screen.dart:22-28` (utrwalone characterization testem, Krok 3).
- Lista czyta lokalną bazę, gdy API zwraca błąd: `lib/data/mood_repository.dart:15-24`.

Znaczenie dla badania: 21 dni × 1 wpis to wpisy robione zwykle wiele godzin po zalogowaniu. Bez zmiany duża część wpisów mogłaby zostać w telefonach, a uczestnik nie miałby żadnego sygnału, że coś jest nie tak. To bezpośrednio grozi „wypadnięciem z badania” z przyczyn technicznych.

Ograniczenie: pełny scenariusz na urządzeniu (logowanie → odczekanie → wpis → sprawdzenie w API) wymaga uruchomienia aplikacji na emulatorze. Scenariusz S7 (`evidence/api_scenarios.md`) nie został wykonany na urządzeniu do dnia oddania; obserwacja opiera się na kodzie, scenariuszu API S5 i testach charakteryzujących (characterization tests).

## 5. Rozmowa z klientem: stan na dzień oddania
**Rozmowa się nie odbyła.** Projekt realizuję w trybie eksternistycznym i oddaję w formie pisemnej (zgoda prowadzącego, który odgrywa klientkę Barbarę). Pytania P1–P5 z sekcji 3 wysłałem prowadzącemu na piśmie razem z oddaniem projektu (`wiadomosc_do_prowadzacego.md`). Do dnia oddania nie mam odpowiedzi.

Konsekwencje dla dossier:
- **Nie wpisuję żadnych odpowiedzi klienta.** Założenia Z1–Z7 z sekcji 2 pozostają niepotwierdzone i w całym dossier są oznaczone jako **[założenie]**.
- Rekomendacja (Krok 2, ADR-001, Krok 5) jest **warunkowa**: dla każdego pytania zapisałem, jaka odpowiedź zmienia wariant albo zakres. Wariant C jest rekomendacją dla scenariusza bazowego, czyli przy założeniach Z1–Z7.
- Liczby zależne od odpowiedzi (proporcja osób z aplikacją, godziny zespołu, stawka zespołu) są oznaczone jako **[założenie]** i policzone dla scenariusza bazowego.

| Pytanie | Odpowiedź klienta | Przyjęte założenie robocze | Co zmieni odpowiedź (zob. Krok 2, „Rekomendacja warunkowa”) |
|---|---|---|---|
| P1 | brak (pytanie wysłane na piśmie) | Z1: 1/3–2/3 uczestników codziennie używa własnego smartfona; przyjęto 20 z 30. | < 1/3 → wariant A; > 2/3 → wariant C z mniejszym kanałem awaryjnym. |
| P2 | brak | Z3: zespół chce wiedzieć o braku wpisu po 2 dniach. | „Dopiero po badaniu” → eksport (US3) staje się Could, kanał awaryjny może być papierowy. |
| P3 | brak | Z7: zespół ma ok. 9 h tygodniowo (27 h w 3 tygodnie). | < 9 h/tydz. → kanał awaryjny tylko papierowy; ≥ 14 h/tydz. i niski wynik P1 → wariant A (telefon). |
| P4 | brak | Z2: jedna ocena dziennie, pora dowolna, notatka opcjonalna. | Wymóg „dokładnie jeden wpis o stałej porze” → walidacja na serwerze i przypomnienie (US5) jako Must, ok. +12 h; wariant C przestaje mieścić się w budżecie bez zdjęcia innej pozycji. |
| P5 | brak | Z5, Z6: skala 1–10 dopuszczalna, brak reakcji klinicznej, wymogi RODO standardowe. | Wymóg reakcji na niski nastrój → ponowna kwalifikacja MDR, poza budżetem; inna skala → zmiana ekranu wpisu (mieści się w US4). |
