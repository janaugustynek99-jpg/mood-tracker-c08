#!/usr/bin/env bash
# Wypisuje dowody z kodu dla twierdzeń T1–T12 (dossier/01_ocena_prototypu.md).
# Nic nie zmienia. Ocena, czy dowód potwierdza status, należy do autora.
# Uruchom z katalogu głównego repo: bash dossier/evidence/pokaz_dowody_T1-T12.sh
cd "$(dirname "$0")/../.." || exit 1
A=mood_tracker; P=mood-tracker-api
h(){ printf '\n===== %s =====\n' "$1"; }
h "T1 przypomnienia: pakiety powiadomień w pubspec.yaml (pusto = brak)"
grep -n -i "notif" $A/pubspec.yaml; grep -rn -i "notification" $A/lib | head -3
h "T2 język: teksty ekranu wpisu, linie 34, 43, 85 + flutter_localizations (pusto = brak)"
sed -n '34p;43p;85p' $A/lib/screens/add_mood_screen.dart; grep -n "flutter_localizations" $A/pubspec.yaml
h "T3 wiele wpisów dziennie: zapis wpisu w API, mood_router.py:38-52 (szukaj sprawdzania daty)"
sed -n 38,52p $P/app/routers/mood_router.py
h "T4 ponowna wysyłka: mood_repository.dart:26-36 (catch = zapis tylko lokalny)"
sed -n 26,36p $A/lib/data/mood_repository.dart
h "T5 odnawianie sesji: wystąpienia 'refresh' w lib/ (tylko zapis tokenu = brak odnawiania)"
grep -rn "refresh" $A/lib
h "T6 dostęp badacza: filtrowanie po użytkowniku, mood_router.py:69 i :102"
sed -n '69p;102p' $P/app/routers/mood_router.py
h "T7 hasła: bcrypt w auth.py"
grep -n "bcrypt" $P/app/auth.py
h "T8 zakres 1-10: schemas.py"
grep -n "ge=1" $P/app/schemas.py
h "T9 strefa czasowa: DateTime.parse bez strefy, mood_entry.dart"
grep -n "DateTime.parse" $A/lib/models/mood_entry.dart
h "T10 potwierdzenie zapisu: add_mood_screen.dart:22-28 (pop bez await i bez komunikatu)"
sed -n 22,28p $A/lib/screens/add_mood_screen.dart
h "T11 duże czcionki: textScaler/textScaleFactor w lib/ (sprawdzenie wymaga emulatora)"
grep -rn "textScale" $A/lib || echo "(brak)"
h "T12 wylogowanie: wywołania logout w ekranach (pusto = żaden ekran nie wywołuje)"
grep -rn "logout" $A/lib/screens; grep -n "logout" $A/lib/providers/auth_provider.dart
printf '\nT3, T5, T8: wyniki uruchomienia API w dossier/evidence/api_scenarios.md (S2, S5, S3); ten sam skrypt verify_api.sh przechodzi w CI.\n'
