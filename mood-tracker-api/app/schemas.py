"""Request/response schemas."""

from datetime import datetime
from pydantic import BaseModel, EmailStr, Field


# ---- Auth -------------------------------------------------------------------

class UserCreate(BaseModel):
    email: EmailStr
    username: str = Field(..., min_length=3, max_length=100)
    password: str = Field(..., min_length=6, max_length=128)


class UserResponse(BaseModel):
    id: int
    email: EmailStr
    username: str
    created_at: datetime

    model_config = {"from_attributes": True}


class Token(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class TokenData(BaseModel):
    user_id: int | None = None


# ---- Moods ------------------------------------------------------------------

class MoodCreate(BaseModel):
    score: int = Field(..., ge=1, le=10, description="Mood score from 1 (worst) to 10 (best)")
    note: str | None = Field(None, max_length=2000, description="Optional journal note")


class MoodResponse(BaseModel):
    id: int
    score: int
    note: str | None
    created_at: datetime

    model_config = {"from_attributes": True}


class MoodList(BaseModel):
    entries: list[MoodResponse]
    total: int


class MoodStats(BaseModel):
    total_entries: int
    average_score: float | None
    min_score: int | None
    max_score: int | None
    date_from: datetime | None
    date_to: datetime | None
