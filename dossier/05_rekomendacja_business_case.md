# Krok 5: rekomendacja i business case

> Rozmowa z klientem się nie odbyła; pytania P1–P5 wysłano na piśmie (Krok 0, sekcja 5). Rekomendacja i liczby dotyczą scenariusza bazowego (założenia Z1–Z7). Liczby oznaczone [założenie] zmienią się po odpowiedziach klienta.

## Rekomendacja (warunkowa)
**W scenariuszu bazowym: wariant mieszany C (adaptacja w okrojonym zakresie + kanał telefoniczny/papierowy).** Scenariusz bazowy to założenia Z1–Z7, niepotwierdzone przez klienta: ok. 20 z 30 osób codziennie używa smartfona, zespół ma ok. 9 h tygodniowo, braki trzeba widzieć po 2 dniach, brak reakcji klinicznej na wpisy.

Uczestnicy, którzy podczas onboardingu samodzielnie dodadzą wpis testowy, korzystają z dostosowanej aplikacji (niezawodny zapis z potwierdzeniem, polski język, czytelny ekran wpisu). Pozostali dostają codzienny telefon albo dzienniczek. Zespół widzi braki w eksporcie i dzwoni po 2 dniach bez wpisu.

Kiedy rekomendacja się zmienia (pełna tabela: Krok 2, „Rekomendacja warunkowa”; ADR-001, „Warunki zmiany decyzji”):
- **jeśli** protokół wymaga reakcji na bardzo niski nastrój (P5), **to** wariant A, bo aplikacja stałaby się wyrobem medycznym poza budżetem;
- **jeśli** mniej niż ok. 1/3 uczestników codziennie używa smartfona (P1), **to** wariant A;
- **jeśli** zespół ma mniej niż ok. 9 h tygodniowo (P3), **to** wariant C z kanałem awaryjnym tylko papierowym;
- **jeśli** braki wystarczy znać po badaniu (P2), **to** wariant C bez eksportu jako Must (taniej o ok. 1 000 zł);
- **jeśli** wymagany jest dokładnie jeden wpis o stałej porze (P4), **to** wariant C z walidacją i przypomnieniem, ale trzeba zawęzić zakres, żeby zmieścić się w 8 000 zł.

### Dowody
1. Obecny prototyp może zatrzymać wpis w telefonie bez wiedzy uczestnika: token wygasa po 30 min, a aplikacja nie odnawia sesji ani nie informuje o zapisie lokalnym (Krok 0, obserwacja; Krok 1, T4, T5, T10; scenariusz S5; characterization testy).
2. Zmiana z Kroku 3 usuwa przyczynę i daje uczestnikowi komunikat; potwierdzone testami AC1–AC5 i mutation testingiem (10/11).
3. Wariant „tylko telefon” to ok. 42 h pracy zespołu w 3 tygodnie [założenie: 4 min na rozmowę], sprzeczne z briefem.
4. Pełna adaptacja (PERT 87,5 h) jest na granicy budżetu, a w scenariuszu pesymistycznym go przekracza.
5. Brak testu z osobami 65+ do dnia oddania (zob. Ograniczenia). Założenie, że część uczestników poradzi sobie z aplikacją, opiera się na odpowiedzi na P1, której jeszcze nie ma.

### Ograniczenia
- Rozmowa z klientem się nie odbyła; odpowiedzi na P1–P5 nie są znane, więc proporcje grup i godziny zespołu to założenia.
- Estymacje i czasy rozmów to założenia, nie pomiary.
- Nie wykonano testu użyteczności z osobami 65+; to pierwszy krok po akceptacji wariantu (pozycja „testy z seniorami” w kosztach).
- Dwa kanały zbierania danych mogą dawać systematyczne różnice; trzeba je uwzględnić w analizie.
- Kwalifikacja „nie wyrób medyczny” obowiązuje tylko przy przeznaczeniu bez reakcji klinicznej.

## TCO (okres: przygotowanie + 1 miesiąc badania + 1 miesiąc na eksport i archiwizację)
| Pozycja | Kwota netto | Typ |
|---|---|---|
| Jednorazowe (Krok 4) | ~7 250 zł | [założenie]/[cennik] |
| Bieżące: 3 miesiące (przygotowanie, badanie, archiwizacja) × ~38 zł (bez Apple) | ~115 zł | [cennik]/[założenie] |
| Ewentualnie Apple Developer (rok, 99 USD) | ~406 zł | [cennik] |
| **TCO (Android)** | **~7 365 zł** | |
| **TCO (z iPhone)** | **~7 770 zł** | |
| **Koszt na uczestnika (÷ 30)** | **~245–259 zł** | |

Porównanie z budżetem: jednorazowo ~7 250 zł ≤ 8 000 zł (zapas ~750 zł, ok. 9%); miesięcznie ~38–72 zł ≤ 250 zł. Ceny sprawdzone 2026-12-13 (Krok 4, „Koszty”).
Do TCO nie wliczono czasu pracy zespołu (~27 h w wariancie C [założenie]), bo stawka zespołu nie jest znana (rozmowa się nie odbyła). Przy stawce S zł/h koszt pracy zespołu to 27 × S zł.

## Praca z agentami AI (z `agent_log.csv`)
| Miara | Wartość | Typ |
|---|---|---|
| Liczba zadań zleconych agentowi | 12 | [dziennik] |
| Łączny czas pracy agenta | 255 min (4 h 15 min) | [dziennik] |
| Łączny czas weryfikacji przez autora | 🟡 `[DO UZUPEŁNIENIA PRZEZ JANA: suma kolumny czas_czlowieka_min]` | [dziennik] |
| Koszt narzędzia AI | 🟡 `[DO UZUPEŁNIENIA PRZEZ JANA: np. część miesięcznej subskrypcji Claude przypadająca na projekt]` | [cennik] |

Obserwacja: agent wykonał większość pracy przygotowawczej (analiza kodu, testy, szkice), ale każde twierdzenie ma dowód możliwy do sprawdzenia bez agenta (`plik:linia`, test, skrypt w `evidence/`). Najcenniejsze okazało się uruchamianie scenariuszy (S5, characterization testy), a nie sama analiza kodu.

## Pitch (5 minut): szkielet
1. **Problem (30 s):** 30 osób 65+, 21 dni, nikt nie może wypaść przez telefon.
2. **Co sprawdziłem (60 s):** uruchomiłem prototyp, 12 twierdzeń z dowodami, scenariusze API.
3. **Najważniejsze odkrycie (60 s):** wpis może zostać w telefonie bez wiedzy uczestnika; pokazać scenariusz S5 i test.
4. **Warianty (60 s):** A / B / C z kosztem i godzinami zespołu.
5. **Rekomendacja i koszt (60 s):** w scenariuszu bazowym wariant C, ~7 250 zł + ~38 zł/mies., ~250 zł na uczestnika; reguły „jeśli P1/P3/P5…, to…”.
6. **Ryzyka i co dalej (30 s):** dwa kanały danych, test z seniorami, decyzje zależne od P1 i P3.

Pytania, na które warto mieć odpowiedź: „Skąd Pan wie, że seniorzy sobie poradzą?”, „Co jeśli ktoś zgubi telefon?”, „Kto ma dostęp do danych?”, „Co się stanie po 7 dniach bez otwierania aplikacji?” (refresh token wygasa po 7 dniach, `config.py`: wtedy potrzebne ponowne logowanie).
