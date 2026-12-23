import unittest
import asyncio
from datetime import datetime, timezone
from unittest.mock import patch, AsyncMock

import httpx
from fastapi.testclient import TestClient
from main import app
from weather_service import get_weather, normalize, search
from recommendations import recommend


def sample():
    ts = int(datetime(2026, 1, 1, 6, tzinfo=timezone.utc).timestamp())
    current = {"dt": ts, "name": "Mysuru", "sys": {"country": "IN"},
               "main": {"temp": 26, "feels_like": 27, "humidity": 65, "pressure": 1012},
               "weather": [{"main": "Clouds", "description": "partly cloudy", "icon": "02d"}],
               "wind": {"speed": 3}}
    forecast = {"city": {"timezone": 19800}, "list": []}
    for i in range(40):
        forecast["list"].append({"dt": ts + 10800 * (i + 1),
            "main": {"temp": 24 + i % 4}, "weather": current["weather"],
            "pop": .1 if i == 0 else .8, "wind": {"speed": 2}})
    return current, forecast


class WeatherTests(unittest.TestCase):
    def test_normalize(self):
        current, forecast = sample()
        data = normalize(current, forecast, {"name": "Mysuru"})
        from schemas import WeatherResponse
        WeatherResponse.model_validate({**data, "location": {"name": "Mysuru", "state": "", "country": "IN", "lat": 12.3, "lon": 76.6}})
        self.assertEqual(data["current"]["temp"], 26)
        self.assertEqual(data["forecast"][0]["time"], "2:30 PM")
        self.assertEqual(len(data["daily"]), 5)
        self.assertEqual(data["current"]["rain"], 10)
        self.assertEqual(data["recommendations"]["Cycling"][0]["rain"], 10)
        self.assertTrue(all(len(v) == 3 for v in data["recommendations"].values()))
        self.assertIn("Rain is possible", data["tip"])

    def test_missing_forecast(self):
        current, forecast = sample()
        forecast["list"] = []
        data = normalize(current, forecast, {"name": "Mysuru"})
        self.assertEqual(data["daily"], [])
        self.assertIsNone(data["current"]["rain"])
        self.assertEqual(data["recommendations"]["Walking"], [])

    def test_order_and_ties(self):
        points = [{"temp": 23, "rain": 0, "wind": 0, "timestamp": 3},
                  {"temp": 23, "rain": 0, "wind": 0, "timestamp": 1},
                  {"temp": 23, "rain": 100, "wind": 10, "timestamp": 2}]
        order = recommend(points, "Cycling")
        self.assertEqual([p["timestamp"] for p in order], [1, 3, 2])
        self.assertEqual(order[-1]["score"], 0)

    def test_http_integration(self):
        current, forecast = sample()
        def handler(req):
            self.assertEqual(req.url.params["appid"], "mock")
            if req.url.path == "/geo/1.0/direct":
                return httpx.Response(200, json=[{"name": "Mysuru", "state": "Karnataka",
                    "country": "IN", "lat": 12.3, "lon": 76.6}])
            self.assertEqual(req.url.params["units"], "metric")
            return httpx.Response(200, json=current if req.url.path.endswith("/weather") else forecast)
        async def run():
            async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
                cities = await search(client, "Mys")
                self.assertEqual(cities[0]["state"], "Karnataka")
                data = await get_weather(client, "Mysuru")
                self.assertEqual(data["location"]["name"], "Mysuru")
                self.assertEqual(len(data["forecast"]), 40)
        with patch.dict("os.environ", {"OPENWEATHER_API_KEY": "mock"}):
            asyncio.run(run())

    def test_routes_and_input_validation(self):
        with TestClient(app) as client:
            self.assertEqual(client.get("/health").json(), {"status": "ok"})
            self.assertEqual(client.get("/weather?lat=12").status_code, 422)
            self.assertEqual(client.get("/recommendations?activity=unknown").status_code, 422)
            with patch.dict("os.environ", {"OPENWEATHER_API_KEY": "", "ALL_PROXY": "", "HTTP_PROXY": "", "HTTPS_PROXY": "", "all_proxy": "", "http_proxy": "", "https_proxy": ""}):
                self.assertEqual(client.get("/weather").status_code, 503)


if __name__ == "__main__":
    unittest.main()
