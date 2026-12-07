"""
Seed the database with synthetic demo accounts and mood entries.

    python scripts/seed_synthetic_data.py [--participants N] [--days N] [--reset]

Accounts: p01@study.example, p02@study.example, ... / demo1234
"""

import argparse
import random
import sys
from datetime import date, datetime, timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from app.auth import hash_password  # noqa: E402
from app.database import Base, SessionLocal, engine  # noqa: E402
from app.models import MoodEntry, User  # noqa: E402

PASSWORD = "demo1234"

NOTES = [
    "Long day, but OK.",
    "Slept badly.",
    "Good walk after work.",
    "Busy shift.",
    "Tired.",
    "Felt calm today.",
    "Headache in the afternoon.",
    "Met friends.",
    "Stressful meeting.",
    "Nothing special.",
]

USUAL_HOURS = [7, 9, 12, 18, 20, 21, 22, 23]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--participants", type=int, default=6)
    parser.add_argument("--days", type=int, default=14)
    parser.add_argument(
        "--start",
        type=date.fromisoformat,
        default=date(2026, 10, 5),
        help="first study date, YYYY-MM-DD (default: 2026-10-05)",
    )
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument(
        "--reset",
        action="store_true",
        help="delete ALL users and entries before seeding",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    rng = random.Random(args.seed)

    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        if args.reset:
            db.query(MoodEntry).delete()
            db.query(User).delete()
            db.commit()

        hashed = hash_password(PASSWORD)
        total_entries = 0

        for n in range(1, args.participants + 1):
            email = f"p{n:02d}@study.example"
            if db.query(User).filter(User.email == email).first():
                print(f"skip {email} (already exists)")
                continue

            user = User(email=email, username=f"p{n:02d}", hashed_password=hashed)
            db.add(user)
            db.flush()

            usual_hour = rng.choice(USUAL_HOURS)
            baseline = rng.randint(4, 8)
            skip_rate = rng.choice([0.0, 0.05, 0.15, 0.3])

            for day in range(args.days):
                if rng.random() < skip_rate:
                    continue
                entries_today = 2 if rng.random() < 0.05 else 1
                for _ in range(entries_today):
                    minutes = usual_hour * 60 + rng.randint(-90, 90)
                    created_at = datetime.combine(
                        args.start, datetime.min.time()
                    ) + timedelta(days=day, minutes=minutes)
                    score = max(1, min(10, baseline + rng.randint(-3, 3)))
                    note = rng.choice(NOTES) if rng.random() < 0.6 else None
                    db.add(
                        MoodEntry(
                            user_id=user.id,
                            score=score,
                            note=note,
                            created_at=created_at,
                        )
                    )
                    total_entries += 1

            print(f"created {email}")

        db.commit()
        print(f"done: {total_entries} entries; password for all accounts: {PASSWORD}")
    finally:
        db.close()


if __name__ == "__main__":
    main()
