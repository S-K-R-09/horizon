
import os
import asyncio
from datetime import datetime, timedelta, timezone

import httpx
from fastapi import HTTPException

from recommendations import ACTIVITIES, recommend

BASE = "https://api.openweathermap.org"


async def request(client, path, params):
    key = os.getenv("OPENWEATHER_API_KEY", "").strip()

    if not key:
        raise HTTPException(
            503, "Weather API key is not configured on the server."
        )

    try:
        res = await client.get(
            BASE + path,
            params={**params, "appid": key}
        )
    except httpx.RequestError:
        raise HTTPException(
            503, "Weather provider is unavailable. Try again."
        )

    if res.status_code == 404:
        raise HTTPException(404, "Location not found.")

    if res.status_code == 429:
        raise HTTPException(
            503, "Weather provider request limit reached. Try later."
        )

    if res.status_code != 200:
        raise HTTPException(
            502, "Weather provider could not return data."
        )

    try:
        return res.json()
    except ValueError:
        raise HTTPException(
            502, "Invalid weather provider response."
        )


async def search(client, city):
    results = await request(
        client,
        "/geo/1.0/direct",
        {"q": city, "limit": 5}
    )

    return [
        {
            "name": p["name"],
            "state": p.get("state", ""),
            "country": p.get("country", ""),
            "lat": p["lat"],
            "lon": p["lon"]
        }
        for p in results
    ]


def local_time(timestamp, offset):
    return datetime.fromtimestamp(
        timestamp,
        timezone(timedelta(seconds=offset))
    )


def point(item, offset):
    date = local_time(item["dt"], offset)

    return {
        "timestamp": item["dt"],
        "date": date.strftime("%Y-%m-%d"),
        "time": date.strftime("%I:%M %p").lstrip("0"),
        "day": date.strftime("%a"),
        "temp": round(item["main"]["temp"], 1),
        "condition": item["weather"][0]["main"],
        "description": item["weather"][0]["description"],
        "icon": item["weather"][0]["icon"],
        "rain": round(item.get("pop", 0) * 100),
        "wind": round(item["wind"]["speed"], 1)
    }


def normalize(current, forecast, location):
    offset = forecast["city"]["timezone"]

    points = [
        point(item, offset)
        for item in forecast["list"]
    ]

    # Group forecast points by date.

    groups = {}

    for p in points:
        groups.setdefault(p["date"], []).append(p)

    # Generate the five-day forecast.

    daily = []

    for date, group in list(groups.items())[:5]:

        representative = min(
            group,
            key=lambda p: abs(
                local_time(p["timestamp"], offset).hour - 12
            )
        )

        daily.append({
            "date": date,
            "day": group[0]["day"],
            "low": min(p["temp"] for p in group),
            "high": max(p["temp"] for p in group),
            "rain": max(p["rain"] for p in group),
            "condition": representative["condition"],
            "description": representative["description"],
            "icon": representative["icon"]
        })

    # Current weather.

    c = current["main"]
    w = current["weather"][0]

    # Upcoming forecast periods for weather tips.

    upcoming = points[:8]

    # Calculate today's and tomorrow's dates
    # using the selected city's local time.

    now = datetime.now(timezone.utc).timestamp()

    today = local_time(now, offset).date()
    tomorrow = today + timedelta(days=1)

    # Select future forecast periods for Today and Tomorrow.

    planning_points = [
        p for p in points
        if p["date"] in (
            today.isoformat(),
            tomorrow.isoformat()
        )
        and p["timestamp"] >= now
    ]

    # Generate weather tips.

    rain = next(
        (p for p in upcoming if p["rain"] >= 60),
        None
    )

    tip = (
        f"Rain is possible around {rain['time']} ({rain['date']})."
        if rain
        else "No high rain probability in the next forecast periods."
    )

    # Generate activity recommendations.

    activity_recommendations = {
        activity: recommend(planning_points, activity)
        for activity in ACTIVITIES
    }

    # Return the complete weather response.

    return {
        "location": location,
        "today_date": today.isoformat(),
        "current": {
            "temp": round(c["temp"], 1),
            "feels_like": round(c["feels_like"], 1),
            "humidity": c["humidity"],
            "pressure": c["pressure"],
            "wind": round(current["wind"]["speed"], 1),
            "condition": w["main"],
            "description": w["description"],
            "icon": w["icon"],
            "rain": upcoming[0]["rain"] if upcoming else None,
            "updated": local_time(
                current["dt"], offset
            ).strftime("%d %b, %I:%M %p")
        },

        "forecast": points,
        "daily": daily,
        "tip": tip,
        "recommendations": activity_recommendations
    }


async def get_weather(
    client,
    city=None,
    lat=None,
    lon=None,
    name=None
):

    # Search for the city if coordinates are not provided.

    if lat is None or lon is None:

        results = await search(
            client,
            city or "Mysuru,IN"
        )

        if not results:
            raise HTTPException(
                404, "No matching city found."
            )

        location = results[0]

        lat = location["lat"]
        lon = location["lon"]

    else:

        location = {
            "name": name or "",
            "state": "",
            "country": "",
            "lat": lat,
            "lon": lon
        }

    params = {
        "lat": lat,
        "lon": lon,
        "units": "metric"
    }

    # Fetch current weather and forecast simultaneously.

    current, forecast = await asyncio.gather(
        request(client, "/data/2.5/weather", params),
        request(client, "/data/2.5/forecast", params)
    )

    if not location["name"]:
        location["name"] = current["name"]

    if not location["country"]:
        location["country"] = current.get(
            "sys", {}
        ).get("country", "")

    try:
        return normalize(current, forecast, location)

    except (KeyError, IndexError, TypeError, ValueError):
        raise HTTPException(
            502, "Weather provider returned incomplete data."
        )
