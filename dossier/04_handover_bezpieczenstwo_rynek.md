# Krok 4: handover, bezpieczeństwo i droga na rynek

## CI (GitHub Actions)
Workflow `.github/workflows/ci.yml`, dwa zadania:
1. **Flutter (ubuntu):** `flutter pub get`, `flutter analyze`, sprawdzenie reguły R1, wszystkie testy (w tym golden). Przy błędzie golden zapisuje obrazy różnic jako artefakt.
2. **API (ubuntu):** instalacja zależności, dane syntetyczne, uruchomienie API, `dossier/evidence/verify_api.sh` (w tym scenariusz wygaśnięcia tokenu).

Dowód udanego uruchomienia: https://github.com/janaugustynek99-jpg/mood-tracker-c08/actions/runs/49278646928 (branch `main`, 2026-12-14, po merge dossier; wszystkie zadania: success). Wcześniejszy run na branchu `dossier`: https://github.com/janaugustynek99-jpg/mood-tracker-c08/actions/runs/48054630647 (2026-12-08).

## Polityka bezpieczeństwa pracy z agentami AI
1. **Uprawnienia.** Agent pracuje na osobnym branchu, z dostępem tylko do tego repozytorium (aplikacja GitHub zainstalowana na jedno repo). Agent nie ma uprawnień do merge'a do `main` ani do zmiany ustawień repozytorium; merge wykonuje człowiek po review człowieka.
2. **Sekrety.** Żadnych haseł, tokenów ani kluczy w repozytorium i w promptach. `SECRET_KEY` produkcyjny ustawiany wyłącznie jako zmienna środowiskowa na serwerze lub w GitHub Secrets. Wartość domyślna z `app/config.py` służy tylko do pracy lokalnej i musi zostać nadpisana przed wdrożeniem. Przed każdym pushem: `git diff --cached` przegląda człowiek; plik `.gitignore` wyklucza `*.db` i `venv/`.
3. **Dane.** Tylko dane syntetyczne (`p01…p06@study.example`). Zakaz wklejania do agenta prawdziwych danych uczestników, zrzutów z prawdziwymi danymi i odpowiedzi z badania.
4. **Serwery MCP.** Dozwolone tylko te, które są potrzebne do zadania (np. GitHub z dostępem do jednego repo). Nowy serwer MCP wymaga decyzji człowieka; nie podłącza się serwerów z dostępem do poczty, dysku czy danych badania.
5. **Zatwierdzanie zmian.** Każda zmiana agenta przechodzi przez PR, CI i review człowieka odnoszące się do `spec.md`. Agent nie wyłącza testów, żeby uzyskać zielone CI.
6. **Ujawnianie AI.** Każdy commit z udziałem agenta ma linie `AI-assisted:`, `Decision:`, `Time:`, `Verified:`; PR zawiera sekcję o udziale AI. Na tej podstawie prowadzony jest `dossier/agent_log.csv`.
7. **Odpowiedzi klienta.** Wprowadza je wyłącznie człowiek; agent nie zgaduje, co klient by odpowiedział.

## Handover test
Tryb eksternistyczny, oddanie pisemne: **test przekazania wykonuje prowadzący podczas oceny**, uruchamiając projekt wyłącznie na podstawie `README.md`.

### Instrukcja dla prowadzącego (cel: 10 minut)
1. `git clone` repozytorium, branch `main`.
2. API: `cd mood-tracker-api && python3 scripts/bootstrap.py && venv/bin/uvicorn app.main:app --reload`, potem `http://127.0.0.1:8000/docs`.
3. Logowanie w Swaggerze: `p01@study.example` / `demo1234`.
4. Aplikacja: `cd mood_tracker && flutter pub get && flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000` (emulator Androida).
5. Testy: `flutter test` (oczekiwane: wszystkie zielone).
6. Scenariusz z obserwacji: API z `ACCESS_TOKEN_EXPIRE_MINUTES=1` + `bash dossier/evidence/verify_api.sh`.
7. Zapisać w tabeli poniżej każdą niejasność i czas.

### Protokół luk
**A. Przebieg próbny agenta w czystym środowisku** (Linux, bez wcześniejszej konfiguracji, 2026-12-07; uruchomienie tylko z README):
| # | Luka / obserwacja | Poprawka |
|---|---|---|
| A1 | Golden testy nie przechodziły (inna platforma niż wzorce). | Wzorce wygenerowane ponownie na Linuksie, opis w README. |
| A2 | README nie mówiło, jak odtworzyć scenariusz wygaśnięcia sesji. | Dodane do README (`ACCESS_TOKEN_EXPIRE_MINUTES=1`, `verify_api.sh`). |
| A3 | README wymaga Pythona 3.11+; sprawdzono, że działa także 3.13 z przypiętymi wersjami. | Brak zmian (informacja w dossier). |
| A4 | `flutter` uruchomiony jako root wyświetla ostrzeżenie; nie blokuje pracy. | Brak zmian. |
| A5 | Brak informacji o tym, gdzie jest dokumentacja projektu. | Sekcja „Project dossier and CI” w README. |

**B. Test przekazania przez prowadzącego**
| # | Co było niejasne / nie działało | Czas | Uwagi |
|---|---|---|---|
| B1 | `[uzupełnia prowadzący]` | | |

## Ścieżka regulacyjna i dokumenty
Przyjęte przeznaczenie (Krok 2): zbieranie danych badawczych, **nie wyrób medyczny**. Ścieżka MDR (ocena zgodności, oznakowanie CE) nie dotyczy, dopóki przeznaczenie się nie zmieni.

Dokumenty potrzebne mimo to:
| Dokument | Podstawa | Kto przygotowuje |
|---|---|---|
| Opis przeznaczenia i uzasadnienie kwalifikacji (z odwołaniem do MDCG 2019-11) | MDR art. 2, MDCG 2019-11 | wykonawca |
| Rejestr czynności przetwarzania | RODO art. 30 | administrator (zespół / uczelnia) |
| DPIA (ocena skutków dla ochrony danych) | RODO art. 35 | administrator z pomocą wykonawcy |
| Klauzula informacyjna i formularz zgody uczestnika | RODO art. 13, art. 9 | zespół badawczy |
| Umowa powierzenia z dostawcą hostingu | RODO art. 28 | administrator |
| Dokumentacja techniczna + instrukcja dla uczestnika (duża czcionka, po polsku) | dobre praktyki, handover | wykonawca |
| Zgoda komisji bioetycznej (obejmująca sposób zbierania danych) | wymogi badania | zespół badawczy |

Jeśli przeznaczenie zmieni się na medyczne (alerty, ocena ryzyka): reguła 11 MDR, system zarządzania jakością (ISO 13485), cykl życia oprogramowania (IEC 62304), zarządzanie ryzykiem (ISO 14971), ocena kliniczna, jednostka notyfikowana. To praktycznie wyklucza budżet 8 000 zł.

## Koszty
Ceny sprawdzone **2026-12-13** na stronach dostawców (źródła pod tabelami). Kursy walut: średnie kursy NBP z 2026-12-10 (tabela A), zaokrąglone: **1 USD = 4,10 zł**, **1 EUR = 4,45 zł** [cennik]. Kwoty netto, bez VAT.

### Jednorazowe
| Pozycja | Kwota netto | Typ | Źródło |
|---|---|---|---|
| Dostosowanie aplikacji (wariant C, ok. 66 h × 90 zł) | ~5 900 zł | [założenie] | estymacja z Kroku 1 |
| Testy z seniorami na danych syntetycznych + poprawki (ok. 12,7 h × 90 zł) | ~1 150 zł | [założenie] | estymacja z Kroku 1 |
| Google Play: konto deweloperskie (dystrybucja przez test wewnętrzny) | 25 USD ≈ 102 zł | [cennik] | Google Play Console Help, sprawdzone 2026-12-13 |
| Druk instrukcji i dzienniczków awaryjnych | ~100 zł | [założenie] | |
| **Razem** | **~7 250 zł** | | limit 8 000 zł |

### Miesięczne
| Pozycja | Kwota netto / mies. | Typ | Źródło |
|---|---|---|---|
| Serwer VPS w UE: Hetzner CX23 (2 vCPU, 4 GB RAM, Niemcy/Finlandia), z adresem IPv4 | 5,99 EUR ≈ 27 zł | [cennik] | hetzner.com/cloud/cost-optimized, sprawdzone 2026-12-13 |
| Kopie zapasowe serwera (Hetzner Backups, 20% ceny serwera) | ~1,20 EUR ≈ 5 zł | [założenie] | wysokość dopłaty nie była sprawdzana przy tej aktualizacji |
| Domena | ~5 zł (60 zł/rok) | [założenie] | |
| Certyfikat TLS (Let's Encrypt) | 0 zł | [cennik] | |
| **Razem (tylko Android)** | **~38 zł** | | limit 250 zł |
| Apple Developer Program, jeśli potrzebny iPhone (TestFlight) | 99 USD/rok ≈ 406 zł/rok ≈ 34 zł/mies. | [cennik] | developer.apple.com/support/enrollment, sprawdzone 2026-12-13 |
| **Razem (Android + iPhone)** | **~72 zł** | | limit 250 zł |

Uwagi do cen:
- Hetzner podniósł ceny chmury od 15 czerwca 2026 (CX23: z 3,99 na 5,49 EUR bez IPv4). Wcześniejsza wersja dossier (2026-12-07) podawała starą cenę 3,49 EUR; poprawione.
- W dniu sprawdzenia strona Hetzner oznaczała plany CX jako „currently unavailable”. Zamiennik w tej samej lokalizacji: CAX11 (ARM, 2 vCPU, 4 GB RAM) za 5,99 EUR bez IPv4, czyli ok. 6,50 EUR (~29 zł) z IPv4 [cennik + założenie dla ceny IPv4]. Zmienia to sumę miesięczną o ok. 2 zł.
- Porównanie z drugim dostawcą: OVHcloud VPS-1 (2 vCore, 4 GB RAM, cotygodniowa kopia zapasowa w cenie) kosztuje 16,32 zł netto/mies. [cennik, ovhcloud.com/pl, 2026-12-13]. Jest tańszy od Hetznera o ok. 15 zł/mies. (z kopiami zapasowymi), więc przy wyborze OVHcloud suma miesięczna spada do ok. 22 zł (Android). Lokalizację centrum danych w UE trzeba wybrać przy zamówieniu [założenie: dostępna lokalizacja w UE]. Na decyzję o wariancie różnica nie wpływa.
- Apple podaje cenę 99 USD „in local currency where available”, więc kwota w złotych przy zakupie może się nieco różnić.

Źródła cen (sprawdzone 2026-12-13): [Hetzner: plany cost-optimized](https://www.hetzner.com/cloud/cost-optimized), [Hetzner: dostosowanie cen 2026](https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/), [Apple: Program Enrollment, sekcja Payment](https://developer.apple.com/support/enrollment/), [OVHcloud: VPS, cennik PL](https://www.ovhcloud.com/pl/vps/cheap-vps/), [Google Play Console Help: rejestracja konta](https://support.google.com/googleplay/android-developer/answer/6112435?hl=en), [kursy NBP z 2026-12-10 (comparic.pl)](https://comparic.pl/dolar-wznawia-wzrosty-euro-atakuje-445-zl-co-dzieje-sie-z-kursem-zlotego-10-12-2026-r/).
