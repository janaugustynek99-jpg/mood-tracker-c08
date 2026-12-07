# AGENTS.md: instrukcje dla agentów AI w tym repozytorium

Projekt zaliczeniowy C08 „Later Years” (kurs *Aplikacje Mobilne w Medycynie*). Prototyp Mood Tracker:
aplikacja Flutter (`mood_tracker/`) + API FastAPI (`mood-tracker-api/`). Klient (fikcyjny): zespół
badawczy, 30 uczestników 65+, 21 dni, 1 wpis dziennie.

## Komendy

```bash
# API
cd mood-tracker-api
python3 scripts/bootstrap.py                 # venv + zależności + dane syntetyczne
venv/bin/uvicorn app.main:app --reload       # http://127.0.0.1:8000/docs
venv/bin/python scripts/seed_synthetic_data.py --reset

# Aplikacja
cd mood_tracker
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000   # emulator Androida

# Dowody z dossier
bash dossier/evidence/verify_api.sh          # API musi działać (zmienna API, domyślnie :8000)
```

Do sprawdzania wygasania sesji uruchom API z `ACCESS_TOKEN_EXPIRE_MINUTES=1`.

## Zasady (obowiązkowe)

1. **Tylko dane syntetyczne.** Żadnych prawdziwych danych osobowych ani zdrowotnych w kodzie, bazie, promptach, zrzutach ekranu.
2. **Brak sekretów w repo.** `SECRET_KEY` i inne wartości tylko przez zmienne środowiskowe / GitHub Secrets.
3. **Agent pracuje na osobnym branchu** i nie wykonuje merge. Merge robi człowiek po code review człowieka.
4. **Każde twierdzenie w `dossier/` ma dowód**: `plik:linia`, wynik testu albo powtarzalny scenariusz. Bez dowodu = „niesprawdzone”.
5. **Agent nie zgaduje odpowiedzi klienta (Barbary).** Miejsca na odpowiedzi klienta oznaczone `[DO UZUPEŁNIENIA PRZEZ JANA]` zostawia puste.
6. **Ujawnianie AI:** każdy commit z udziałem agenta ma linie `AI-assisted:`, `Decision:`, `Time:`, `Verified:`. Linię `Verified:` wypełnia człowiek po własnym sprawdzeniu.
7. **Jedna zmiana w kodzie na PR**, zgodna z `dossier/spec.md`. Nie wyłączaj testów, żeby uzyskać zielone CI.
8. Ceny i informacje rynkowe zawsze ze źródłem i datą sprawdzenia.

## Architektura (skrót)

- Ekrany (`lib/screens`) → providery Riverpod (`lib/providers`) → `MoodRepository` (`lib/data`) → `MoodApiService`/`ApiClient` (`lib/services`) lub `DatabaseHelper` (sqflite).
- Reguła: ekrany nie importują `api_client.dart` ani `database_helper.dart`.
- API: `app/routers/auth_router.py` (JWT access 30 min + refresh 7 dni), `app/routers/mood_router.py`, SQLite.

## Zakres analizy

Szczegółowo: ekran dodawania wpisu (`add_mood_screen.dart`) i lista wpisów (`home_screen.dart`).
Poza zakresem: rejestracja, statystyki, szczegóły/usuwanie wpisu.
