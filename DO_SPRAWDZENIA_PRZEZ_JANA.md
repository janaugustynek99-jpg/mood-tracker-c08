# 🟡 Do sprawdzenia przez Jana przed oddaniem

Projekt przygotował w większości agent AI (Claude Code). Kurs ocenia **Twoją weryfikację i Twoje decyzje**, więc te punkty musisz wykonać sam. W dokumentach są oznaczone 🟡. Po zrobieniu wszystkiego usuń ten plik albo zostaw go z zaznaczonymi polami.

## A. Tylko Ty (zasady kursu)
- [ ] **Rozmowa z klientem** (prowadzący jako Barbara): zadaj pytania P1–P5 i wpisz odpowiedzi w `dossier/00_przygotowanie_rozmowy.md`, sekcja 5.
- [ ] Po rozmowie zaktualizuj: status w `dossier/adr/ADR-001-wybor-wariantu.md`, kwalifikację w `02_…md` (linia o P5), liczby w wariantach (`02`) i w `05`.
- [ ] **Tabela twierdzeń** (`dossier/01_ocena_prototypu.md`): przy każdym T1–T12 sprawdź dowód (otwórz `plik:linia` albo uruchom skrypt) i zaznacz `[x]` w ostatniej kolumnie. Zmień status, jeśli się nie zgadzasz.
- [ ] **Decision / Verified:** w `dossier/agent_log.csv` uzupełnij kolumny `czas_czlowieka_min`, `co_zweryfikowal_czlowiek`, `decyzja_czlowieka` (11 wierszy). Commity mają te linie jako szablon; historii nie zmieniamy, więc obowiązuje dziennik.
- [ ] Wpisz sumy w `05_rekomendacja_business_case.md` (czas weryfikacji, koszt narzędzia AI) i stawkę zespołu klienta, jeśli ją poznasz.
- [ ] Sprawdź ceny (Hetzner, Apple, Google Play) i zaktualizuj datę w `04_…md` (sekcja Koszty).

## B. Zalecane (wzmacnia dowody)
- [ ] Scenariusz S7 na emulatorze (`dossier/evidence/api_scenarios.md`): ok. 15 min, potwierdza obserwację z Kroku 0 na urządzeniu.
- [ ] T11: emulator z czcionką systemową 200%, ekran dodawania wpisu.
- [ ] Opcjonalnie: pokaż ekran dodawania wpisu 1–2 osobom 65+ (**tylko dane syntetyczne**) i wpisz wynik w `05`, dowód 5.
- [ ] Przeczytaj cały `dossier/` i popraw sformułowania, z którymi się nie zgadzasz. Na panelu musisz umieć obronić każde zdanie.

## C. Robi prowadzący przy ocenie (tryb pisemny bez drugiej pary)
- [ ] Wyślij wiadomość: szkic w `dossier/wiadomosc_do_prowadzacego.md` (wpisz imię, nazwisko i numer albumu). Dodaj prowadzącego jako współpracownika repo (Settings → Collaborators).
- Code review PR 2: instrukcja i lista samokontroli w `dossier/03_wklad_inzynierski.md`.
- Handover test: instrukcja i protokół w `dossier/04_handover_bezpieczenstwo_rynek.md`.

## D. Na końcu (Ty, nie agent)
- [ ] Merge **PR 1** (dossier → main) po przeczytaniu.
- [ ] Merge **PR 2** (zmiana w kodzie) **dopiero po review prowadzącego**.
- [ ] Usuń stary branch `feature/save-feedback-token-refresh` (zawiera przypadkowy commit z dokumentacją; PR 2 używa `feature/session-refresh-save-feedback`).
- [ ] Przećwicz 5-minutowy pitch (szkielet w `05`).
