from pydantic import BaseModel


class City(BaseModel):
    name: str
    state: str
    country: str
    lat: float
    lon: float


class ForecastPoint(BaseModel):
    timestamp: int
    date: str
    time: str
    day: str
    temp: float
    condition: str
    description: str
    icon: str
    rain: int
    wind: float


class Recommendation(ForecastPoint):
    score: int
    reason: str

class DailyWeather(BaseModel):
    date: str
    day: str
    low: float
    high: float
    rain: int
    condition: str
    description: str
    icon: str


class CurrentWeather(BaseModel):
    temp: float
    feels_like: float
    humidity: int
    pressure: int
    wind: float
    condition: str
    description: str
    icon: str
    rain: int | None
    updated: str

class WeatherResponse(BaseModel):
    location: City
    today_date: str
    current: CurrentWeather
    forecast: list[ForecastPoint]
    daily: list[DailyWeather]
    tip: str
    recommendations: dict[str, list[Recommendation]]