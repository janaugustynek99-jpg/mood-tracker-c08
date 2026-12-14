# Scenariusze weryfikacji API (dane syntetyczne)

Wykonane przez agenta 2026-12-07 (ok. 23:15 UTC) na kodzie z commita `51d5831` (stan z zipa).
Środowisko: Linux, Python 3.13, zależności z `requirements.txt`, baza tymczasowa SQLite.

Uruchomienie:
```bash
cd mood-tracker-api
export DATABASE_URL=sqlite:////tmp/c08test.db
venv/bin/python scripts/seed_synthetic_data.py --reset
ACCESS_TOKEN_EXPIRE_MINUTES=1 venv/bin/uvicorn app.main:app --port 8000
# w drugim terminalu, z katalogu głównego repo:
bash dossier/evidence/verify_api.sh
```

## S1. Lista endpointów (OpenAPI)
```
POST /auth/register   POST /auth/login   POST /auth/refresh   GET /auth/me
POST /moods   GET /moods   GET /moods/stats/summary
GET /moods/{mood_id}   PUT /moods/{mood_id}   DELETE /moods/{mood_id}   GET /
```
Wniosek: brak endpointu dla badacza (lista wszystkich uczestników, eksport). Każdy endpoint `/moods` filtruje po zalogowanym użytkowniku (`mood_router.py:69,102`).

## S2. Dwa wpisy tego samego dnia
```
POST /moods {"score":4} -> 201
POST /moods {"score":5} -> 201 {"id":85,"score":5,"note":null,"created_at":"2026-12-07T23:14:38.491219"}
```
Wniosek: API nie ogranicza liczby wpisów dziennie.

## S3. Walidacja oceny
```
POST /moods {"score":11} -> 422 "Input should be less than or equal to 10"
POST /moods {"score":0}  -> 422
```

## S4. Format daty
`created_at` jest zwracany bez strefy czasowej (`2026-12-07T23:14:38.491219`, czas UTC serwera). W aplikacji `DateTime.parse` (`mood_entry.dart:63`) traktuje taki napis jako czas lokalny telefonu; utrwalone testem `test/characterization/current_behavior_test.dart` („created_at bez strefy…”). Skutek w Polsce (UTC+1/UTC+2): godzina wyświetlana o 1–2 h za wcześnie, a wpis zrobiony tuż po północy może się pokazać z datą poprzedniego dnia.

## S5. Wygaśnięcie tokenu (ACCESS_TOKEN_EXPIRE_MINUTES=1)
```
(po 65 s) GET /moods z tym samym tokenem -> 401 {"detail":"Could not validate credentials"}
```

## S6. Odświeżenie sesji
```
POST /auth/refresh?refresh_token=<token>      -> 200 (nowa para tokenów)
POST /auth/refresh  body {"refresh_token":…}  -> 422 (API oczekuje parametru w query)
```
Uwaga bezpieczeństwa: refresh token w adresie URL może trafiać do logów serwera i proxy.

## S7. Scenariusz na urządzeniu (niewykonany)
Nie wykonano do dnia oddania (brak emulatora). Obserwacja z Kroku 0 opiera się na kodzie, scenariuszu S5 i testach charakteryzujących. Kroki poniżej pozwalają powtórzyć scenariusz na urządzeniu.
1. API z `ACCESS_TOKEN_EXPIRE_MINUTES=1`; aplikacja na emulatorze z `main` (stan z zipa).
2. Zaloguj się jako `p01@study.example`, odczekaj 2 min, dodaj wpis z oceną 3 i notatką „test S7”.
3. Sprawdź, czy wpis jest na liście w aplikacji, a potem w Swaggerze (`/docs`, zalogowany jako p01) `GET /moods`.
4. Powtórz na branchu `feature/session-refresh-save-feedback` i zanotuj komunikat po zapisie.
Wynik: nie wykonano.

## S8. Dane syntetyczne z seedera (domyślne parametry: 6 osób, 14 dni)
```
p01@study.example dni z wpisem: 14 | dni z >1 wpisem: 1 | zakres: 2026-10-05 - 2026-10-18 | wpisów: 15
p02@study.example dni z wpisem: 13 | dni z >1 wpisem: 1 | zakres: 2026-10-05 - 2026-10-18 | wpisów: 14
p03@study.example dni z wpisem: 14 | dni z >1 wpisem: 0 | zakres: 2026-10-05 - 2026-10-18 | wpisów: 14
p04@study.example dni z wpisem: 13 | dni z >1 wpisem: 1 | zakres: 2026-10-05 - 2026-10-18 | wpisów: 14
p05@study.example dni z wpisem: 8 | dni z >1 wpisem: 1 | zakres: 2026-10-05 - 2026-10-15 | wpisów: 9
p06@study.example dni z wpisem: 14 | dni z >1 wpisem: 3 | zakres: 2026-10-05 - 2026-10-18 | wpisów: 17
```
Wniosek: dane demo zawierają dni z dwoma wpisami i dni bez wpisu (`seed_synthetic_data.py:85-92`); godzina 23:00 ± 90 min (`:36,92`) może przesunąć wpis na kolejny dzień kalendarzowy. Hasła są hashowane bcrypt (prefiks `$2b$` w bazie).
