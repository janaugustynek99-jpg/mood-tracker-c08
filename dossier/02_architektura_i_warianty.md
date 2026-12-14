# Krok 2: architektura, wymagania i warianty

## Diagram C4: poziom 1 (kontekst)
```mermaid
C4Context
  title Mood Tracker w badaniu C08 (stan obecny)
  Person(uczestnik, "Uczestnik 65+", "Codziennie dodaje ocenę nastroju")
  Person(badacz, "Zespół badawczy", "Potrzebuje danych wszystkich uczestników")
  System(mt, "Mood Tracker", "Aplikacja mobilna + API")
  Rel(uczestnik, mt, "Dodaje wpis, przegląda swoje wpisy")
  Rel(badacz, mt, "BRAK interfejsu: dostęp tylko do pliku bazy na serwerze")
```

## Diagram C4: poziom 2 (kontenery)
```mermaid
C4Container
  title Kontenery Mood Tracker
  Person(uczestnik, "Uczestnik 65+")
  System_Boundary(phone, "Telefon uczestnika") {
    Container(app, "Aplikacja mobilna", "Flutter, Riverpod", "Ekrany logowania, listy, dodawania wpisu")
    ContainerDb(local, "Lokalna baza", "sqflite", "Kopia wpisów + wpisy niewysłane")
    ContainerDb(secure, "Bezpieczny magazyn", "flutter_secure_storage", "Access i refresh token")
  }
  System_Boundary(srv, "Serwer") {
    Container(api, "API", "FastAPI, JWT", "/auth/*, /moods/*")
    ContainerDb(db, "Baza", "SQLite", "users, mood_entries")
  }
  Rel(uczestnik, app, "Używa")
  Rel(app, local, "Czyta/zapisuje")
  Rel(app, secure, "Czyta/zapisuje tokeny")
  Rel(app, api, "HTTP JSON, Bearer JWT")
  Rel(api, db, "SQLAlchemy")
```

### Weryfikacja diagramu w kodzie
| Element / zależność | Dowód |
|---|---|
| Aplikacja → API (HTTP JSON, Bearer) | `lib/services/api_client.dart` (`_getHeaders`, `Authorization: Bearer`) |
| Adres API z `--dart-define` | `lib/config.dart:2-5` |
| Aplikacja → sqflite | `lib/data/database_helper.dart:16-31` (tabela `mood_entries`) |
| Aplikacja → secure storage (tokeny) | `lib/services/auth_service.dart:25-28` |
| Ekrany → providery → repozytorium → serwis/baza | `add_mood_screen.dart:23`, `mood_provider.dart:14-17`, `mood_repository.dart:26-36` |
| API → SQLite (SQLAlchemy) | `app/database.py`, `app/config.py` (`DATABASE_URL`) |
| API: endpointy `/auth/*`, `/moods/*` | `evidence/api_scenarios.md` S1 |
| Brak interfejsu dla badacza | S1: brak endpointów admin/eksport |
| Reguła: ekrany nie importują `api_client`/`database_helper` | `grep -rn "api_client\|database_helper" mood_tracker/lib/screens` → 0 wyników |

## Przeznaczenie (intended purpose)
„Mood Tracker służy dorosłym uczestnikom badania naukowego do samodzielnego, codziennego zapisu subiektywnej oceny nastroju w skali 1–10 (z opcjonalną notatką) oraz zespołowi badawczemu do zbierania tych danych na potrzeby analizy naukowej. Oprogramowanie nie służy diagnozowaniu, monitorowaniu stanu klinicznego, przewidywaniu ryzyka ani podejmowaniu decyzji terapeutycznych wobec uczestnika.”

## Wstępna kwalifikacja regulacyjna
- **Czy to wyrób medyczny?** Według art. 2 pkt 1 MDR (rozporządzenie (UE) 2017/745) wyrobem jest oprogramowanie przeznaczone przez producenta do celów medycznych (m.in. diagnozowanie, monitorowanie, leczenie choroby). Przy powyższym przeznaczeniu aplikacja wyłącznie zbiera dane badawcze i nie przetwarza ich na korzyść konkretnego pacjenta. Zgodnie ze schematem decyzyjnym MDCG 2019-11 (krok 3: czy oprogramowanie wykonuje działanie na danych wykraczające poza przechowywanie, archiwizację, komunikację lub proste wyszukiwanie?) aplikacja jedynie przechowuje i przesyła dane. **Wniosek wstępny: nie jest wyrobem medycznym.**
- **Granica:** jeśli zespół miałby reagować na niskie oceny (np. alert dla psychologa) albo aplikacja miałaby oceniać ryzyko depresji, przeznaczenie staje się medyczne i trzeba powtórzyć kwalifikację (reguła 11 załącznika VIII MDR, prawdopodobnie klasa IIa lub wyższa). Pytanie P5 z Kroku 0.
- **Co obowiązuje zawsze:** RODO. Ocena nastroju to dana dotycząca zdrowia (art. 4 pkt 15, art. 9 RODO). Potrzebne: podstawa przetwarzania (zgoda uczestnika w badaniu lub art. 9 ust. 2 lit. j), informacja dla uczestnika, prawdopodobnie DPIA (art. 35: dane szczególnej kategorii, osoby starsze jako grupa wymagająca szczególnej ochrony), umowa powierzenia z dostawcą hostingu, hosting w EOG.
- **Status kwalifikacji:** warunkowa. Opiera się na założeniu Z5 (brak reakcji klinicznej na wpisy), niepotwierdzonym przez klienta: pytanie P5 wysłane na piśmie, bez odpowiedzi do dnia oddania (Krok 0, sekcja 5). Jeśli protokół wymaga reagowania na niski nastrój, ta kwalifikacja przestaje obowiązywać.

## Wymagania (user stories, priorytet MoSCoW)
| ID | Historia | Kryterium akceptacji (testowalne) | Priorytet |
|---|---|---|---|
| US1 | Jako uczestnik chcę wiedzieć, czy mój wpis dotarł do badaczy, żeby nie martwić się, że coś zgubiłem. | Po zapisie widzę komunikat „zapisano” albo „zapisano tylko w telefonie”. | Must |
| US2 | Jako uczestnik chcę móc dodać wpis dzień po dniu bez ponownego logowania. | Po wygaśnięciu access tokenu wpis trafia na serwer bez logowania (do 7 dni). | Must |
| US3 | Jako badacz chcę wiedzieć, kto nie zrobił wpisu wczoraj. | Eksport CSV: uczestnik × dzień, puste pola dla braków. | Should (zależy od P2) |
| US4 | Jako uczestnik chcę widzieć aplikację po polsku i dużymi literami. | Wszystkie teksty ekranu wpisu po polsku; ekran czytelny przy czcionce 200%. | Should |
| US5 | Jako uczestnik chcę dostać przypomnienie o wpisie. | Lokalne powiadomienie o wybranej godzinie. | Could |
| US6 | Jako badacz chcę, żeby wpisy niewysłane trafiły na serwer później. | Po odzyskaniu sieci wpisy lokalne są wysyłane bez duplikatów. | Should |

## Warianty dla klienta
Wolumen: 30 osób × 21 dni = **630 wpisów**. Koszt pracy zespołu liczony jako godziny; stawka zespołu nieznana (nie padła w rozmowie, bo rozmowy nie było), dlatego praca zespołu jest podana w godzinach, nie w złotych. Stawka dewelopera **[założenie]** 90 zł/h netto.

### Wariant A: uproszczenie procesu (telefon + papier, bez aplikacji)
- Badacz dzwoni codziennie albo uczestnik wypełnia papierowy dzienniczek, odbierany po badaniu.
- **Praca zespołu [założenie]:** telefon 630 × ok. 4 min (z ponownymi próbami) ≈ **42 h** w 3 tygodnie (≈ 14 h/tydz.). Papier: wydanie 30 dzienniczków + przepisanie 630 wpisów × 0,5 min ≈ 5 h + odbiór.
- **Koszt jednorazowy:** ~0 zł technologii; druk dzienniczków **[założenie]** < 100 zł.
- **Ryzyka:** obciążenie zespołu (sprzeczne z briefem: „nie może codziennie pomagać”), wpływ rozmówcy na odpowiedź, w wersji papierowej wpisy uzupełniane z pamięci i brak wiedzy o brakach w trakcie badania.

### Wariant B: adaptacja prototypu, tylko aplikacja
- Pełne dostosowanie (wszystkie luki z Kroku 1).
- **Koszt [założenie]:** PERT 87,5 h ≈ 7 900 zł + koszty bieżące (Krok 4).
- **Ryzyka:** przekroczenie budżetu przy wariancie pesymistycznym (152 h ≈ 13 700 zł); osoby, które nie poradzą sobie z telefonem, wypadają z badania, czyli dokładnie to, czego klient chce uniknąć.

### Wariant C: model mieszany (rekomendowany w scenariuszu bazowym)
- Aplikacja w okrojonym zakresie: niezawodny zapis (US1, US2, US6), polski język i czytelny ekran wpisu (US4), eksport dla badacza (US3).
- Podczas onboardingu każdy uczestnik próbuje samodzielnie dodać wpis testowy. Kto nie da rady, dostaje codzienny telefon albo dzienniczek.
- Telefon awaryjny od badacza po 2 dniach bez wpisu (widoczne w eksporcie).
- **Koszt [założenie]:** ok. 6,5 + 13 + 8,3 + 12,3 + 11 + 4,3 + 10,7 ≈ 66 h ≈ 5 900 zł + testy z seniorami (zob. Krok 5).
- **Praca zespołu [założenie]:** przy podziale 20 osób w aplikacji / 10 telefonicznie: onboarding 30 × 20 min = 10 h, 10 × 21 × 4 min = 14 h telefonów, interwencje po brakach ~3 h, łącznie ≈ **27 h**.
- **Ryzyka:** dwa kanały danych (różnica trybu zbierania, trzeba ją opisać w analizie), zależność od proporcji z P1.

### Porównanie
| | A. Uproszczenie | B. Adaptacja pełna | C. Mieszany |
|---|---|---|---|
| Koszt jednorazowy [założenie] | ~100 zł | ~7 900 zł (do 13 700 zł) | ~5 900–7 000 zł |
| Koszt miesięczny [cennik] | 0 zł | ~38–72 zł | ~38–72 zł |
| Praca zespołu | ~42 h (telefon) | ~10–15 h + wsparcie | ~27 h |
| Ryzyko utraty uczestnika przez technologię | brak | wysokie | niskie |
| Dane widoczne w trakcie badania | telefon: tak; papier: nie | tak | tak |

## Rekomendacja warunkowa
Rozmowa z klientem się nie odbyła, a pytania P1–P5 wysłano na piśmie (Krok 0, sekcja 5). Dlatego rekomendacja nie jest jednym wariantem, tylko regułą: **jeśli odpowiedź X, to wariant Y**. Żadna z poniższych odpowiedzi nie pochodzi od klienta.

**Scenariusz bazowy [założenie Z1–Z7]:** ok. 20 z 30 osób codziennie używa smartfona, zespół chce widzieć braki po 2 dniach, ma ok. 9 h tygodniowo, wystarcza jedna ocena dziennie o dowolnej porze, brak reakcji klinicznej. **W tym scenariuszu rekomenduję wariant C.**

| Pytanie | Jeśli odpowiedź… | …to | Dlaczego |
|---|---|---|---|
| P1: ile osób codziennie używa smartfona | mniej niż ok. 1/3 (< 10 osób) | **wariant A** (telefon albo papier) | Aplikację dostosowywałoby się dla kilku osób; koszt ~6 000 zł bez proporcjonalnej korzyści. |
| | od 1/3 do 2/3 | **wariant C** (bazowy) | Obie grupy są duże; mieszany model chroni przed wypadnięciem. |
| | więcej niż 2/3 (> 20 osób) | **wariant C** z mniejszym kanałem awaryjnym | Mniej telefonów (np. 5 osób × 21 × 4 min ≈ 7 h). Wariant B nadal odrzucony, bo nawet jedna osoba bez smartfona wypadłaby z badania. |
| P2: kiedy zespół musi wiedzieć o braku wpisu | tego samego dnia albo po 2 dniach | eksport dla badacza (US3) jako **Must** | Bez niego zespół nie zobaczy braków w trakcie badania (T6). |
| | dopiero po badaniu | US3 jako Could; kanał awaryjny może być **papierowy** | Oszczędza ok. 11 h pracy deweloperskiej i część telefonów. |
| P3: ile godzin tygodniowo ma zespół | mniej niż ok. 9 h | wariant C, ale kanał awaryjny **tylko papierowy** | Telefony dla 10 osób to ok. 14 h w 3 tygodnie plus onboarding. |
| | 14 h lub więcej | wariant A (telefon) staje się realny | Rozstrzyga wtedy P1: przy niskim P1 → A, w pozostałych przypadkach → C. |
| P4: pora i liczba wpisów | wystarcza jedna ocena dziennie o dowolnej porze | bez zmian w zakresie | API przyjmuje dowolną liczbę wpisów (T3); analiza bierze np. pierwszy wpis dnia. |
| | dokładnie jeden wpis o stałej porze | walidacja na serwerze + przypomnienie (US5) jako Must, ok. +12 h | Wariant C przekracza wtedy budżet o ok. 370 zł (78 h × 90 zł + pozostałe pozycje z Kroku 4); trzeba zdjąć z zakresu inną pozycję albo uzyskać zgodę na przekroczenie. |
| P5: protokół i komisja bioetyczna | brak reakcji klinicznej, skala dowolna | kwalifikacja „nie wyrób medyczny” obowiązuje | zob. „Wstępna kwalifikacja regulacyjna”. |
| | inna skala niż 1–10 | zmiana ekranu wpisu w ramach US4 | Mieści się w estymacji ekranu wpisu (12,3 h). |
| | wymagana reakcja na bardzo niski nastrój | **nie wdrażać aplikacji w tym budżecie**; wariant A z procedurą reakcji po stronie zespołu | Przeznaczenie staje się medyczne (reguła 11 MDR); ścieżka MDR wyklucza budżet 8 000 zł. |
| | wymóg hostingu w UE, DPIA | bez zmiany wariantu | Hetzner w Niemczech/Finlandii spełnia wymóg EOG; DPIA i umowę powierzenia przygotowuje administrator (Krok 4). |

Kolejność rozstrzygania: najpierw P5 (może wykluczyć aplikację), potem P1 (wybór A albo C), potem P3 i P2 (kształt kanału awaryjnego), na końcu P4 (zakres).

Decyzja: [adr/ADR-001-wybor-wariantu.md](adr/ADR-001-wybor-wariantu.md). Zmiana do wykonania w Kroku 3: [spec.md](spec.md).
