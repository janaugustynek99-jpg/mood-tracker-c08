"""
Prepare the local environment: venv, pinned dependencies, demo data.

Idempotent; safe to run before every launch.

    python3 scripts/bootstrap.py      (Windows: py -3 scripts\\bootstrap.py)
"""

import hashlib
import subprocess
import sys
import venv
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VENV = ROOT / "venv"
REQUIREMENTS = ROOT / "requirements.txt"
STAMP = VENV / ".requirements.sha256"
DB = ROOT / "mood_tracker.db"


def venv_python() -> Path:
    if sys.platform == "win32":
        return VENV / "Scripts" / "python.exe"
    return VENV / "bin" / "python"


def main() -> None:
    if sys.version_info < (3, 11):
        sys.exit(f"Python 3.11+ required, found {sys.version.split()[0]}")

    python = venv_python()
    if not python.exists():
        print(f"Creating virtual environment in {VENV}", flush=True)
        venv.create(VENV, with_pip=True)

    digest = hashlib.sha256(REQUIREMENTS.read_bytes()).hexdigest()
    if not STAMP.exists() or STAMP.read_text().strip() != digest:
        print("Installing dependencies", flush=True)
        subprocess.run(
            [str(python), "-m", "pip", "install", "-q", "-r", str(REQUIREMENTS)],
            check=True,
        )
        STAMP.write_text(digest)

    if not DB.exists():
        print("Seeding demo data", flush=True)
        subprocess.run(
            [str(python), str(ROOT / "scripts" / "seed_synthetic_data.py")],
            cwd=ROOT,
            check=True,
        )

    print("Environment ready.", flush=True)


if __name__ == "__main__":
    main()
