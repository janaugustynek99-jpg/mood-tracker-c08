# 🟡 Do zrobienia przez Jana przed oddaniem (ok. 45–60 min)

Agent uzupełnił wszystko, co mógł: rozmowa z klientem opisana jako nieodbyta, rekomendacja warunkowa (02, 05, ADR-001), ceny z 2026-12-13 (04), gotowy mail. Zostały rzeczy, które kurs każe zrobić **Tobie**. Agent ich nie dotykał.

## 1. Tabela twierdzeń T1–T12 (ok. 20 min)
Plik: `dossier/01_ocena_prototypu.md`, ostatnia kolumna.
1. W katalogu repo uruchom: `bash dossier/evidence/pokaz_dowody_T1-T12.sh`. Skrypt tylko wypisuje fragmenty kodu, na które powołuje się tabela (nic nie zmienia).
2. Dla każdego T porównaj wydruk z kolumną „Dowód”. Pytanie kontrolne: czy ten fragment naprawdę pokazuje to, co mówi status?
   - T1, T2, T12: puste wyniki grep = brak funkcji → „fałszywe”.
   - T3, T5, T8: dodatkowo przeczytaj S2, S5, S3 w `dossier/evidence/api_scenarios.md`.
   - T11: bez emulatora zostaw „niesprawdzalne” i zaznacz `[x]` przy tym statusie (albo sprawdź emulator z czcionką 200%, ok. 10 min).
3. Zaznacz `[x]`. Jeśli się nie zgadzasz, zmień status i dopisz jedno zdanie dlaczego.
Bez terminala: te same pliki i linie otworzysz na GitHubie (branch `dossier`), klikając numer linii.

## 2. `dossier/agent_log.csv`, kolumny człowieka (ok. 15 min)
Dla 12 wierszy uzupełnij `czas_czlowieka_min`, `co_zweryfikowal_czlowiek`, `decyzja_czlowieka`. Wpisuj zgodnie z prawdą, krótko, np.:
- czas: ile minut faktycznie poświęciłeś na ten krok (czytanie, sprawdzanie); szacunek jest OK, byle uczciwy;
- co zweryfikował: „przeczytałem diff”, „uruchomiłem skrypt z pkt 1”, „sprawdziłem ceny na stronach z 04”;
- decyzja: „akceptuję”, „akceptuję z poprawką: …”, „odrzucam: …”.
Wiersz 12 to dzisiejsza aktualizacja (rekomendacja warunkowa, ceny, mail): przeczytaj zmiany w PR i oceń.
Potem w `dossier/05_rekomendacja_business_case.md` wpisz sumę minut i koszt narzędzia AI (np. część miesięcznej subskrypcji).

## 3. Przeczytaj to, czego musisz bronić (ok. 10 min)
`02_…md` sekcja „Rekomendacja warunkowa” i `adr/ADR-001`. Jeśli jakaś reguła „jeśli X, to Y” Ci nie pasuje, popraw ją. Opcjonalnie sprawdź 1 cenę z `04` (link jest w tabeli).

## 4. Wysyłka (ok. 5 min)
- Mail: `dossier/wiadomosc_do_prowadzacego.md`. Wpisz imię, nazwisko, numer albumu i wyślij z P1–P5.
- Merge PR z aktualizacją do brancha `dossier`, potem PR 1 do `main` (po przeczytaniu). PR 2 dopiero po review prowadzącego.
- Po odpowiedzi prowadzącego dodaj go jako współpracownika repo (Settings → Collaborators).

## Opcjonalnie (wzmacnia dowody, nie jest konieczne)
- Scenariusz S7 na emulatorze (`dossier/evidence/api_scenarios.md`), ok. 15 min.
- Usuń stary branch `feature/save-feedback-token-refresh`.
- Przećwicz 5-minutowy pitch (szkielet w `05`).
