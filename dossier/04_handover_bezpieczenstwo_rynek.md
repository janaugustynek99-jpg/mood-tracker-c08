# Krok 4: handover, bezpieczeństwo i droga na rynek

## CI (GitHub Actions)
Workflow `.github/workflows/ci.yml`, trzy zadania:
1. **Flutter (ubuntu):** `flutter pub get`, `flutter analyze`, sprawdzenie reguły R1, wszystkie testy poza golden.
2. **Flutter golden (macOS):** testy golden na platformie, na której prawdopodobnie powstały wzorce.
3. **API (ubuntu):** instalacja zależności, dane syntetyczne, uruchomienie API, `dossier/evidence/verify_api.sh` (w tym scenariusz wygaśnięcia tokenu).

Dowód udanego uruchomienia: `[link do zielonego runu, uzupełnić po pierwszym przebiegu]`

## Polityka bezpieczeństwa pracy z agentami AI
1. **Uprawnienia.** Agent pracuje na osobnym branchu, z dostępem tylko do tego repozytorium (aplikacja GitHub zainstalowana na jedno repo). Agent nie ma uprawnień do merge'a do `main` ani do zmiany ustawień repozytorium; merge wykonuje człowiek po review człowieka.
2. **Sekrety.** Żadnych haseł, tokenów ani kluczy w repozytorium i w promptach. `SECRET_KEY` produkcyjny ustawiany wyłącznie jako zmienna środowiskowa na serwerze lub w GitHub Secrets. Wartość domyślna z `app/config.py` służy tylko do pracy lokalnej i musi zostać nadpisana przed wdrożeniem. Przed każdym pushem: `git diff --cached` przegląda człowiek; plik `.gitignore` wyklucza `*.db` i `venv/`.
3. **Dane.** Tylko dane syntetyczne (`p01…p06@study.example`). Zakaz wklejania do agenta prawdziwych danych uczestników, zrzutów z prawdziwymi danymi i odpowiedzi z badania.
4. **Serwery MCP.** Dozwolone tylko te, które są potrzebne do zadania (np. GitHub z dostępem do jednego repo). Nowy serwer MCP wymaga decyzji człowieka; nie podłącza się serwerów z dostępem do poczty, dysku czy danych badania.
5. **Zatwierdzanie zmian.** Każda zmiana agenta przechodzi przez PR, CI i review człowieka odnoszące się do `spec.md`. Agent nie wyłącza testów, żeby uzyskać zielone CI.
6. **Ujawnianie AI.** Każdy commit z udziałem agenta ma linie `AI-assisted:`, `Decision:`, `Time:`, `Verified:`; PR zawiera sekcję o udziale AI. Na tej podstawie prowadzony jest `dossier/agent_log.csv`.
7. **Odpowiedzi klienta.** Wprowadza je wyłącznie człowiek; agent nie zgaduje, co klient by odpowiedział.

## Handover test (10 minut z parą)
`[DO UZUPEŁNIENIA PRZEZ JANA]`
- Para: `[…]`, data: `[…]`
- Czy uruchomili API i aplikację tylko z `README.md`: `[tak/nie, czas]`

### Protokół luk
| # | Co było niejasne / nie działało | Kto zgłosił | Poprawka (commit) |
|---|---|---|---|
| 1 | `[…]` | `[…]` | `[…]` |

Luki znane przed testem (agent): golden testy nie przechodzą na Linuksie; README nie mówi, jak uruchomić API na Pythonie 3.13 (sprawdzone: działa z przypiętymi wersjami); brak informacji, że do scenariusza wygaśnięcia sesji trzeba ustawić `ACCESS_TOKEN_EXPIRE_MINUTES=1`.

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
Ceny sprawdzone 2026-12-07; `[DO PONOWNEJ WERYFIKACJI PRZEZ JANA przed oddaniem]`.

### Jednorazowe
| Pozycja | Kwota netto | Typ | Źródło |
|---|---|---|---|
| Dostosowanie aplikacji (wariant C, ok. 66 h × 90 zł) | ~5 900 zł | [założenie] | estymacja z Kroku 1 |
| Testy z seniorami na danych syntetycznych + poprawki (ok. 12,7 h × 90 zł) | ~1 150 zł | [założenie] | estymacja z Kroku 1 |
| Google Play: konto deweloperskie (jeśli dystrybucja przez test wewnętrzny) | 25 USD ≈ 100 zł | [cennik] | opłata jednorazowa, zob. źródła |
| Druk instrukcji i dzienniczków awaryjnych | ~100 zł | [założenie] | |
| **Razem** | **~7 250 zł** | | limit 8 000 zł |

### Miesięczne
| Pozycja | Kwota netto / mies. | Typ | Źródło |
|---|---|---|---|
| Serwer VPS w UE (np. Hetzner CX23) | ok. 3,49 EUR + ewentualna podwyżka 2026 ≈ 15–25 zł | [cennik] | hetzner.com/cloud, whtop.com (2026-12-07) |
| Domena | ~5 zł (60 zł/rok) | [założenie] | |
| Certyfikat TLS (Let's Encrypt) | 0 zł | [cennik] | |
| Kopie zapasowe serwera | ~5 zł | [założenie] | |
| Apple Developer Program, jeśli potrzebny iPhone (TestFlight) | 99 USD/rok ≈ 35 zł/mies. | [cennik] | developer.apple.com/support/enrollment |
| **Razem** | **~25–70 zł** | | limit 250 zł |

Źródła cen: [Hetzner: dostosowanie cen](https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/), [whtop: Hetzner CX23](https://www.whtop.com/amp/plans/hetzner.com/144086), [Apple: rejestracja w programie](https://developer.apple.com/support/enrollment/), [Google Play: koszt konta](https://magora-systems.com/google-play-developer-account-cost/). Kursy walut **[założenie]**: 1 USD ≈ 4 zł, 1 EUR ≈ 4,3 zł.
