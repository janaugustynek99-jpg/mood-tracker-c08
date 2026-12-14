# Dossier projektu C08 „Later Years”

Dokumentacja projektowa prowadzona krok po kroku według pakietu studenta.

| Sekcja | Plik | Status |
|---|---|---|
| Krok 0: przygotowanie do rozmowy | [00_przygotowanie_rozmowy.md](00_przygotowanie_rozmowy.md) | gotowe; rozmowa się nie odbyła, pytania P1–P5 wysłane na piśmie |
| Krok 1: ocena prototypu | [01_ocena_prototypu.md](01_ocena_prototypu.md) | dowody gotowe; statusy do potwierdzenia przez autora (`evidence/pokaz_dowody_T1-T12.sh`) |
| Krok 2: architektura, wymagania, warianty | [02_architektura_i_warianty.md](02_architektura_i_warianty.md), [adr/ADR-001-wybor-wariantu.md](adr/ADR-001-wybor-wariantu.md), [spec.md](spec.md) | gotowe; rekomendacja warunkowa (zależna od P1–P5) |
| Krok 3: wkład inżynierski | [03_wklad_inzynierski.md](03_wklad_inzynierski.md) | zmiana i testy gotowe; review wykonuje prowadzący przy ocenie |
| Krok 4: handover, bezpieczeństwo, rynek | [04_handover_bezpieczenstwo_rynek.md](04_handover_bezpieczenstwo_rynek.md) | gotowe; handover test wykonuje prowadzący przy ocenie |
| Krok 5: rekomendacja i business case | [05_rekomendacja_business_case.md](05_rekomendacja_business_case.md) | gotowe; rekomendacja warunkowa, ceny z 2026-12-13 |
| Lista rzeczy do zrobienia przez autora | [../DO_SPRAWDZENIA_PRZEZ_JANA.md](../DO_SPRAWDZENIA_PRZEZ_JANA.md) | 🟡 |
| Wiadomość do prowadzącego (oddanie + P1–P5) | [wiadomosc_do_prowadzacego.md](wiadomosc_do_prowadzacego.md) | do wysłania przez autora |
| Dziennik pracy z agentem | [agent_log.csv](agent_log.csv) | uzupełniany na bieżąco |
| Dowody (skrypty, wyniki) | [evidence/](evidence/) | |

## Zasady oznaczeń
- 🟡 `[DO UZUPEŁNIENIA PRZEZ JANA]`: miejsce, które może wypełnić tylko autor (odpowiedzi klienta, własne decyzje, wyniki review, handover test).
- **Status twierdzeń**: `prawdziwe`, `fałszywe`, `niesprawdzalne`. Status wpisany przez agenta jest oznaczony „(agent)” i wymaga potwierdzenia przez autora.
- Ceny: źródło + data sprawdzenia. Każda pozycja kalkulacji oznaczona jako **[cennik]**, **[dziennik]** albo **[założenie]**.
- Wszystkie dane w aplikacji i w dowodach są syntetyczne (konta `p01…p06@study.example`).

## Udział AI
Szkice tego katalogu przygotował agent Claude Code (model Opus 5.5) na podstawie kodu, uruchomionych testów i scenariuszy opisanych w `evidence/`. Decyzje, weryfikacja i kontakt z klientem należą do autora; szczegóły w `agent_log.csv`.
