"""Application settings, read from environment variables."""

import os


# ---- Security ---------------------------------------------------------------
SECRET_KEY: str = os.getenv(
    "SECRET_KEY",
    "dev-secret-key-change-me-in-production",
)
ALGORITHM: str = "HS256"

# Token lifetimes
ACCESS_TOKEN_EXPIRE_MINUTES: int = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "30"))
REFRESH_TOKEN_EXPIRE_DAYS: int = int(os.getenv("REFRESH_TOKEN_EXPIRE_DAYS", "7"))

# ---- Database ---------------------------------------------------------------
DATABASE_URL: str = os.getenv("DATABASE_URL", "sqlite:///./mood_tracker.db")
