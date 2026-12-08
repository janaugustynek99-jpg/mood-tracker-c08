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
- 🟡 `[DO UZUPEŁNIENIA PRZEZ JANA: potwierdź z odpowiedzią klienta na P5]`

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
Wolumen: 30 osób × 21 dni = **630 wpisów**. Koszt pracy zespołu liczony jako godziny; stawka zespołu 🟡 `[DO UZUPEŁNIENIA: zapytać klienta]`. Stawka dewelopera **[założenie]** 90 zł/h netto.

### Wariant A: uproszczenie procesu (telefon + papier, bez aplikacji)
- Badacz dzwoni codziennie albo uczestnik wypełnia papierowy dzienniczek, odbierany po badaniu.
- **Praca zespołu [założenie]:** telefon 630 × ok. 4 min (z ponownymi próbami) ≈ **42 h** w 3 tygodnie (≈ 14 h/tydz.). Papier: wydanie 30 dzienniczków + przepisanie 630 wpisów × 0,5 min ≈ 5 h + odbiór.
- **Koszt jednorazowy:** ~0 zł technologii; druk dzienniczków **[założenie]** < 100 zł.
- **Ryzyka:** obciążenie zespołu (sprzeczne z briefem: „nie może codziennie pomagać”), wpływ rozmówcy na odpowiedź, w wersji papierowej wpisy uzupełniane z pamięci i brak wiedzy o brakach w trakcie badania.

### Wariant B: adaptacja prototypu, tylko aplikacja
- Pełne dostosowanie (wszystkie luki z Kroku 1).
- **Koszt [założenie]:** PERT 87,5 h ≈ 7 900 zł + koszty bieżące (Krok 4).
- **Ryzyka:** przekroczenie budżetu przy wariancie pesymistycznym (152 h ≈ 13 700 zł); osoby, które nie poradzą sobie z telefonem, wypadają z badania, czyli dokładnie to, czego klient chce uniknąć.

### Wariant C: model mieszany (rekomendowany roboczo)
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
| Koszt miesięczny | 0 zł | ~25–60 zł | ~25–60 zł |
| Praca zespołu | ~42 h (telefon) | ~10–15 h + wsparcie | ~27 h |
| Ryzyko utraty uczestnika przez technologię | brak | wysokie | niskie |
| Dane widoczne w trakcie badania | telefon: tak; papier: nie | tak | tak |

Decyzja: [adr/ADR-001-wybor-wariantu.md](adr/ADR-001-wybor-wariantu.md). Zmiana do wykonania w Kroku 3: [spec.md](spec.md).
