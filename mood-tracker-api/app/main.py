"""Mood Tracker API."""

from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.database import Base, engine
from app.routers import auth_router, mood_router


@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(bind=engine)
    print("Database tables created (if they did not exist).")

    yield

    print("Application shutting down.")


app = FastAPI(
    title="Mood Tracker API",
    description=(
        "REST API backend for the Mood Tracker mobile application."
    ),
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_router.router)
app.include_router(mood_router.router)


@app.get("/", tags=["Health"])
def health_check() -> dict:
    return {"status": "ok", "message": "Mood Tracker API is running"}
