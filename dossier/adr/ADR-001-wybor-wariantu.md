# ADR-001: Wybór wariantu zbierania danych w badaniu C08

- **Status:** proponowany, warunkowy. Rozmowa z klientem się nie odbyła; pytania P1–P5 wysłane na piśmie, bez odpowiedzi do dnia oddania (Krok 0, sekcja 5). Decyzja obowiązuje dla scenariusza bazowego (założenia Z1–Z7) i zmienia się według reguł poniżej.
- **Data:** 2026-12-08, aktualizacja 2026-12-13 (rekomendacja warunkowa)
- **Autor:** Jan (szkic: agent Claude Code)

## Kontekst
- 30 uczestników 65+, 21 dni, 1 wpis dziennie; nikt nie może wypaść z powodu obsługi telefonu.
- Budżet 8 000 zł netto jednorazowo, 250 zł miesięcznie; mały zespół bez codziennego wsparcia.
- Prototyp może po cichu zatrzymywać wpisy w telefonie (Krok 0, obserwacja; Krok 1, T4, T5, T10).
- Brak interfejsu dla badacza (T6); interfejs tylko po angielsku (T2).
- Pełna adaptacja (PERT 87,5 h) jest na granicy budżetu, a w wariancie pesymistycznym go przekracza.

## Decyzja
W scenariuszu bazowym **[założenie Z1–Z7, niepotwierdzone przez klienta]** wybieramy **wariant C (mieszany)**: aplikacja dostosowana w okrojonym zakresie (niezawodny zapis, polski język, czytelny ekran wpisu, eksport dla badacza) dla osób, które w onboardingu samodzielnie dodadzą wpis testowy, oraz telefon lub papier dla pozostałych, z telefonem awaryjnym po 2 dniach bez wpisu.

Pierwszym krokiem technicznym jest zmiana opisana w `spec.md` (odnawianie sesji i widoczny wynik zapisu), bo bez niej żaden wariant z aplikacją nie daje wiarygodnych danych.

## Rozważane alternatywy
- **A. Tylko telefon/papier:** odrzucone, bo ~42 h pracy zespołu w 3 tygodnie przy założeniu „zespół nie może codziennie pomagać”; papier nie pokazuje braków w trakcie badania.
- **B. Tylko aplikacja, pełna adaptacja:** odrzucone, bo ryzyko przekroczenia budżetu i wykluczenia osób, które nie poradzą sobie z telefonem.

## Konsekwencje
- (+) Nikt nie wypada z badania z przyczyn technicznych; koszt w budżecie.
- (+) Zespół widzi braki w trakcie badania (eksport).
- (−) Dwa kanały danych: w analizie trzeba uwzględnić tryb zbierania jako zmienną.
- (−) Onboarding (ok. 20 min na osobę) wymaga obecności lub rozmowy z badaczem.
- (−) Przypomnienia (US5) i pełna synchronizacja w tle mogą nie zmieścić się w budżecie.

## Warunki zmiany decyzji
Pełna tabela: Krok 2, „Rekomendacja warunkowa”. Najważniejsze reguły:
- **P5:** jeśli protokół wymaga reakcji na bardzo niski nastrój → aplikacja staje się wyrobem medycznym; nie wdrażamy jej w tym budżecie, wybieramy wariant A z procedurą po stronie zespołu.
- **P1:** jeśli mniej niż ok. 1/3 uczestników codziennie używa smartfona → wariant A. Jeśli więcej niż 2/3 → wariant C z mniejszym kanałem awaryjnym.
- **P3:** jeśli zespół ma mniej niż ok. 9 h tygodniowo → wariant C z kanałem awaryjnym tylko papierowym.
- **P2:** jeśli braki wystarczy znać po badaniu → eksport dla badacza (US3) schodzi do Could.
- **P4:** jeśli wymagany jest dokładnie jeden wpis o stałej porze → +ok. 12 h; trzeba zawęzić zakres, żeby zmieścić się w 8 000 zł.

Gdy odpowiedzi przyjdą, status zmienia się na „zaakceptowany” (odpowiedzi zgodne ze scenariuszem bazowym) albo „zastąpiony” nowym ADR.
