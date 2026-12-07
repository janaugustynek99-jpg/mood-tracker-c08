import sqlite3, sys, collections
db = sqlite3.connect(sys.argv[1])
rows = db.execute("select u.email, date(m.created_at), count(*) from mood_entries m join users u on u.id=m.user_id where m.created_at < '2026-12-01' group by 1,2").fetchall()
per_user = collections.defaultdict(dict)
for e,d,c in rows: per_user[e][d]=c
for e in sorted(per_user):
    days = per_user[e]
    print(e, "dni z wpisem:", len(days), "| dni z >1 wpisem:", sum(1 for c in days.values() if c>1), "| zakres:", min(days), "-", max(days), "| wpisów:", sum(days.values()))
print("hashed sample:", db.execute("select substr(hashed_password,1,4) from users limit 1").fetchone())
