#!/bin/bash
# Prosty mutation testing: każdy mutant to jedna podmiana tekstu w zmienionym kodzie.
# Uruchamia testy dotyczące zmiany; mutant "zabity", gdy testy nie przechodzą.
# Użycie: bash dossier/evidence/mutation_test.sh   (z katalogu głównego repo, wymaga flutter)
cd "$(dirname "$0")/../../mood_tracker" || exit 1
TESTS="test/services/api_client_refresh_test.dart test/screens/add_mood_feedback_test.dart test/data/mood_repository_property_test.dart test/characterization"
mutants=(
"lib/services/api_client.dart|response.statusCode == 401 \&\& await|response.statusCode == 403 \&\& await"
"lib/services/api_client.dart|response.statusCode == 401 \&\& await _authService.refreshTokens()|response.statusCode == 401 \&\& !(await _authService.refreshTokens())"
"lib/services/api_client.dart|if (response.statusCode < 200|if (response.statusCode < 100"
"lib/services/auth_service.dart|if (response.statusCode == 200) {|if (response.statusCode == 201) {"
"lib/services/auth_service.dart|    await deleteTokens();\n    return false;|    return false;"
"lib/services/auth_service.dart|      return false;\n    }\n    await deleteTokens();|      await deleteTokens();\n      return false;\n    }\n    await deleteTokens();"
"lib/services/auth_service.dart|'refresh_token': refreshToken|'refresh_token': 'x'"
"lib/data/mood_repository.dart|return AddMoodResult(entry, savedToServer: false);|return AddMoodResult(entry, savedToServer: true);"
"lib/data/mood_repository.dart|return AddMoodResult(entry, savedToServer: true);|return AddMoodResult(entry, savedToServer: false);"
"lib/screens/add_mood_screen.dart|onPressed: _saving ? null : _submitMood|onPressed: _submitMood"
"lib/screens/add_mood_screen.dart|? AddMoodScreen.savedMessage|? AddMoodScreen.localOnlyMessage"
)
killed=0; total=0
for m in "${mutants[@]}"; do
  IFS='|' read -r file from to <<< "$m"
  cp "$file" /tmp/mut_backup
  python3 -I -c "import sys;p,a,b=sys.argv[1:];s=open(p).read();a=a.replace('\\\\n','\n').replace('\\\\','');b=b.replace('\\\\n','\n').replace('\\\\','');assert a in s,('not found',a);open(p,'w').write(s.replace(a,b,1))" "$file" "$from" "$to" || { cp /tmp/mut_backup "$file"; echo "SKIP (nie znaleziono): $from"; continue; }
  total=$((total+1))
  if flutter test $TESTS >/dev/null 2>&1; then echo "PRZEŻYŁ: $file: $from -> $to"; else echo "zabity:  $file: $from -> $to"; killed=$((killed+1)); fi
  cp /tmp/mut_backup "$file"
done
echo "WYNIK: zabite $killed / $total mutantów"
