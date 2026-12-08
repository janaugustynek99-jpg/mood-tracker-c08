# Krok 5: rekomendacja i business case

> Szkic. Liczby oznaczone [założenie] trzeba zaktualizować po odpowiedziach klienta (Krok 0, sekcja 5).

## Rekomendacja
**Wariant mieszany (adaptacja w okrojonym zakresie + kanał telefoniczny/papierowy).**

Uczestnicy, którzy podczas onboardingu samodzielnie dodadzą wpis testowy, korzystają z dostosowanej aplikacji (niezawodny zapis z potwierdzeniem, polski język, czytelny ekran wpisu). Pozostali dostają codzienny telefon albo dzienniczek. Zespół widzi braki w eksporcie i dzwoni po 2 dniach bez wpisu.

### Dowody
1. Obecny prototyp może zatrzymać wpis w telefonie bez wiedzy uczestnika: token wygasa po 30 min, a aplikacja nie odnawia sesji ani nie informuje o zapisie lokalnym (Krok 0, obserwacja; Krok 1, T4, T5, T10; scenariusz S5; characterization testy).
2. Zmiana z Kroku 3 usuwa przyczynę i daje uczestnikowi komunikat; potwierdzone testami AC1–AC5 i mutation testingiem (10/11).
3. Wariant „tylko telefon” to ok. 42 h pracy zespołu w 3 tygodnie [założenie: 4 min na rozmowę], sprzeczne z briefem.
4. Pełna adaptacja (PERT 87,5 h) jest na granicy budżetu, a w scenariuszu pesymistycznym go przekracza.
5. 🟡 `[DO UZUPEŁNIENIA PRZEZ JANA: wynik sprawdzenia z osobami 65+ na danych syntetycznych, np. „4 z 5 osób samodzielnie dodało wpis w < 2 min”]`

### Ograniczenia
- Estymacje i czasy rozmów to założenia, nie pomiary.
- Test użyteczności (jeśli wykonany) na bardzo małej próbie.
- Dwa kanały zbierania danych mogą dawać systematyczne różnice; trzeba je uwzględnić w analizie.
- Kwalifikacja „nie wyrób medyczny” obowiązuje tylko przy przeznaczeniu bez reakcji klinicznej.

## TCO (okres: przygotowanie + 1 miesiąc badania + 1 miesiąc na eksport i archiwizację)
| Pozycja | Kwota netto | Typ |
|---|---|---|
| Jednorazowe (Krok 4) | ~7 250 zł | [założenie]/[cennik] |
| Bieżące: 3 miesiące (przygotowanie, badanie, archiwizacja) × ~25 zł (bez Apple) | ~75 zł | [cennik] |
| Ewentualnie Apple Developer (rok) | ~400 zł | [cennik] |
| **TCO (Android)** | **~7 325 zł** | |
| **TCO (z iPhone)** | **~7 725 zł** | |
| **Koszt na uczestnika (÷ 30)** | **~244–258 zł** | |

Porównanie z budżetem: jednorazowo ~7 250 zł ≤ 8 000 zł (zapas ~750 zł, ok. 9%); miesięcznie ~25–70 zł ≤ 250 zł.
Do TCO nie wliczono czasu pracy zespołu (~27 h w wariancie C [założenie]); stawka zespołu 🟡 `[DO UZUPEŁNIENIA: zapytać klienta]`.

## Praca z agentami AI (z `agent_log.csv`)
| Miara | Wartość | Typ |
|---|---|---|
| Liczba zadań zleconych agentowi | 11 | [dziennik] |
| Łączny czas pracy agenta | 225 min (3 h 45 min) | [dziennik] |
| Łączny czas weryfikacji przez autora | 🟡 `[DO UZUPEŁNIENIA PRZEZ JANA: suma kolumny czas_czlowieka_min]` | [dziennik] |
| Koszt narzędzia AI | 🟡 `[DO UZUPEŁNIENIA PRZEZ JANA: np. część miesięcznej subskrypcji Claude przypadająca na projekt]` | [cennik] |

Obserwacja: agent wykonał większość pracy przygotowawczej (analiza kodu, testy, szkice), ale każde twierdzenie ma dowód możliwy do sprawdzenia bez agenta (`plik:linia`, test, skrypt w `evidence/`). Najcenniejsze okazało się uruchamianie scenariuszy (S5, characterization testy), a nie sama analiza kodu.

## Pitch (5 minut): szkielet
1. **Problem (30 s):** 30 osób 65+, 21 dni, nikt nie może wypaść przez telefon.
2. **Co sprawdziłem (60 s):** uruchomiłem prototyp, 12 twierdzeń z dowodami, scenariusze API.
3. **Najważniejsze odkrycie (60 s):** wpis może zostać w telefonie bez wiedzy uczestnika; pokazać scenariusz S5 i test.
4. **Warianty (60 s):** A / B / C z kosztem i godzinami zespołu.
5. **Rekomendacja i koszt (60 s):** wariant C, ~7 250 zł + ~25 zł/mies., ~250 zł na uczestnika.
6. **Ryzyka i co dalej (30 s):** dwa kanały danych, test z seniorami, decyzje zależne od P1 i P3.

Pytania, na które warto mieć odpowiedź: „Skąd Pan wie, że seniorzy sobie poradzą?”, „Co jeśli ktoś zgubi telefon?”, „Kto ma dostęp do danych?”, „Co się stanie po 7 dniach bez otwierania aplikacji?” (refresh token wygasa po 7 dniach, `config.py`: wtedy potrzebne ponowne logowanie).
