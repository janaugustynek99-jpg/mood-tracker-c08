# Wiadomość do prowadzącego (oddanie projektu + pytania do klienta)

> Szkic przygotował agent AI. Przeczytaj, wpisz dane w nawiasach kwadratowych i wyślij sam.

**Temat:** C08 „Later Years”: oddanie projektu w formie pisemnej i pytania do klientki (P1–P5)

Dzień dobry,

zgodnie z Pana zgodą oddaję projekt C08 „Later Years” w formie pisemnej (tryb eksternistyczny).

**Repozytorium:** https://github.com/janaugustynek99-jpg/mood-tracker-c08 (prywatne; proszę o login GitHub, dodam Pana jako współpracownika).
- PR 1 (`dossier` → `main`): dossier kroków 0–5, ADR-001, `spec.md`, `agent_log.csv`, CI. Punkt wejścia: `dossier/README.md`.
- PR 2 (`feature/session-refresh-save-feedback` → `dossier`): zmiana w kodzie (odnawianie sesji po 401 i widoczny wynik zapisu) z testami.

**Rozmowa z klientem.** Rozmowa się nie odbyła. Poniżej przesyłam na piśmie pytania do Pani Barbary. W dossier nie wpisałem żadnych odpowiedzi; rekomendacja jest warunkowa („jeśli odpowiedź X, to wariant Y”), a scenariusz bazowy opiera się na jawnie oznaczonych założeniach (`dossier/00_przygotowanie_rozmowy.md`, sekcja 5; `dossier/02_architektura_i_warianty.md`, „Rekomendacja warunkowa”).

1. **P1.** Ile osób z 30 ma smartfon, z którego korzysta co najmniej raz dziennie, i do czego go używa (rozmowy, SMS, WhatsApp, zdjęcia)?
2. **P2.** Po jakim czasie zespół musi wiedzieć, że ktoś nie zrobił wpisu: tego samego dnia, po 2 dniach, czy dopiero po badaniu?
3. **P3.** Ile godzin tygodniowo ktoś z zespołu może przeznaczyć na kontakt z uczestnikami (telefony, wsparcie)?
4. **P4.** Czy wpis musi być o określonej porze dnia i co, jeśli ktoś zrobi dwa wpisy w ciągu dnia albo żadnego?
5. **P5.** Czy protokół lub komisja bioetyczna narzuca skalę oceny, sposób przechowywania danych albo reakcję na bardzo niski nastrój?

**Elementy wymagające drugiej pary.** Code review PR 2 (krok 3) i 10-minutowy handover test (krok 4) przygotowałem do wykonania przez Pana przy ocenie:
- review: kryteria akceptacji w `dossier/spec.md` i lista samokontroli w `dossier/03_wklad_inzynierski.md`,
- handover: instrukcja na 10 minut tylko z `README.md` i protokół luk w `dossier/04_handover_bezpieczenstwo_rynek.md`.

Merge PR 2 wykonam dopiero po Pana review. Jeśli woli Pan, żeby te elementy wykonała wskazana para, proszę o informację, z kim mam się wymienić.

Z poważaniem
[Imię i nazwisko], nr albumu [numer albumu]
