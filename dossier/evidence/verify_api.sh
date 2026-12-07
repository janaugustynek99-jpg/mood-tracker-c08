#!/bin/bash
B=${API:-http://localhost:8000}
echo "== paths"; curl -s $B/openapi.json | python3 -c "import json,sys; d=json.load(sys.stdin); [print(m.upper(),p) for p,v in d['paths'].items() for m in v]"
TOK=$(curl -s -X POST $B/auth/login -d 'username=p01@study.example&password=demo1234' | python3 -c "import json,sys; print(json.load(sys.stdin)['access_token'])")
REF=$(curl -s -X POST $B/auth/login -d 'username=p01@study.example&password=demo1234' | python3 -c "import json,sys; print(json.load(sys.stdin)['refresh_token'])")
H="Authorization: Bearer $TOK"
echo "== two entries same day"
curl -s -o /dev/null -w "%{http_code}\n" -X POST $B/moods -H "$H" -H 'Content-Type: application/json' -d '{"score":4}'
curl -s -X POST $B/moods -H "$H" -H 'Content-Type: application/json' -d '{"score":5}'; echo
echo "== score 11"; curl -s -w " %{http_code}\n" -X POST $B/moods -H "$H" -H 'Content-Type: application/json' -d '{"score":11}' | cut -c1-120
echo "== score 0"; curl -s -o /dev/null -w "%{http_code}\n" -X POST $B/moods -H "$H" -H 'Content-Type: application/json' -d '{"score":0}'
echo "== other user's entry id 1 as p01 (p01 owns?)"; 
echo "== wait 65s for expiry"; sleep 65
curl -s -w " %{http_code}\n" $B/moods -H "$H" | cut -c1-100
echo "== refresh via query param"; curl -s -o /dev/null -w "%{http_code}\n" -X POST "$B/auth/refresh?refresh_token=$REF"
echo "== refresh via json body"; curl -s -w " %{http_code}\n" -X POST "$B/auth/refresh" -H 'Content-Type: application/json' -d "{\"refresh_token\":\"$REF\"}" | cut -c1-120
