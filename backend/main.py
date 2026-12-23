from fastapi import FastAPI, Query, HTTPException
from dotenv import load_dotenv
from pathlib import Path
import httpx

from weather_service import get_weather, search
from recommendations import ACTIVITIES
from schemas import City, WeatherResponse, Recommendation

load_dotenv(Path(__file__).with_name(".env"))
app = FastAPI(title="Horizon Weather API", version="1.0")


@app.get("/health")
async def health():
    return {"status": "ok"}


@app.get("/search", response_model=list[City])
async def search_city(city: str = Query(min_length=1, max_length=100)):
    async with httpx.AsyncClient(timeout=12) as client:
        return await search(client, city.strip())


@app.get("/weather", response_model=WeatherResponse)
async def weather(city: str = Query(default="Mysuru,IN", max_length=100),
                  lat: float | None = Query(default=None, ge=-90, le=90),
                  lon: float | None = Query(default=None, ge=-180, le=180),
                  name: str | None = Query(default=None, max_length=100)):
    if (lat is None) != (lon is None):
        raise HTTPException(422, "Provide both latitude and longitude.")
    async with httpx.AsyncClient(timeout=12) as client:
        return await get_weather(client, city, lat, lon, name)


@app.get("/recommendations", response_model=list[Recommendation])
async def recommendations(city: str = Query(default="Mysuru,IN", max_length=100),
                          activity: str = "Cycling"):
    if activity not in ACTIVITIES:
        raise HTTPException(422, "Unknown activity.")
    async with httpx.AsyncClient(timeout=12) as client:
        result = await get_weather(client, city)
    return result["recommendations"][activity]
