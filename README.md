
# Horizon

### Smart Weather and Activity Planning System

A full-stack Android application designed to provide
location-specific weather forecasts and recommend suitable
time slots for outdoor activities through a rule-based
weather recommendation engine.

**Beyond the forecast.**

## Core Features

- **Current Weather:** Current temperature, feels-like temperature,
  humidity, atmospheric pressure, wind speed and rain probability.
- **Weather Forecast:** Five-day forecasts, three-hour temperature
  visualization and upcoming temperature ranges.
- **City Search:** Search cities and retrieve location-specific
  weather information using the OpenWeather Geocoding API.
- **Activity Planning:** Recommend suitable time slots for outdoor
  activities based on temperature, rain probability and wind speed.
- **Weather Insights:** Weather-based tips, day/night illustrations
  and recommendation explanations.

## Application Screenshots

| **Today** | **Forecast** | **Activity Planner** |
| :---: | :---: | :---: |
| <img src="screenshots/today.png" width="250"> | <img src="screenshots/forecast.png" width="250"> | <img src="screenshots/planner.png" width="250"> |

## Technology Stack

| **Layer** | **Technology** |
| --- | --- |
| Frontend | Flutter, Dart |
| State Management | setState, FutureBuilder |
| Backend | Python, FastAPI |
| Data Validation | Pydantic |
| Weather Provider | OpenWeather API |
| Frontend Networking | HTTP |
| Backend Networking | HTTPX |
| API Documentation | Swagger UI |
| API Architecture | REST API |
| Version Control | Git, GitHub |

## System Architecture

```mermaid
flowchart TD
    A[Flutter Android Application]
    B[FastAPI Backend]
    C[Weather Service]
    D[OpenWeather API]
    E[Weather Data Processing]
    F[Activity Recommendation Engine]

    A <-->|REST API / JSON| B
    B --> C
    C <-->|HTTP Requests| D
    C --> E
    E --> F
    E --> B
    F --> B
```

The Flutter frontend communicates with the FastAPI backend
through REST APIs. The backend retrieves and processes weather
data, generates activity recommendations and returns structured
JSON responses to the application.

## Activity Recommendation Engine

Horizon uses a deterministic, rule-based weighted scoring
algorithm to evaluate upcoming weather conditions.

### Supported Activities

| **Activity** | **Primary Considerations** |
| --- | --- |
| Walking | Comfortable temperature and low rain probability |
| Cycling | Low wind speed and low rain probability |
| Outdoor Study | Comfortable temperature and suitable daylight hours |
| Drying Clothes | Warm temperature and low rain probability |
| College Commute | Low rain probability and preferred commute hours |

### Scoring Algorithm

```text
Suitability Score = 100
                  - Rain Penalty
                  - Temperature Penalty
                  - Wind Penalty
```

Each activity uses different preferred temperatures,
penalty weights and preferred time ranges.

The resulting scores are restricted to a range of 0–100,
and forecast periods are ranked according to their
suitability.

### Recommendation Workflow

```mermaid
flowchart TD
    A[Upcoming Weather Forecasts]
    B[Filter Activity-Specific Time Slots]
    C[Evaluate Rain Temperature and Wind]
    D[Calculate Suitability Scores]
    E[Rank Forecast Periods]
    F[Best Match and Alternative Time Slots]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
```

Each recommendation includes a suitability score,
recommended time, weather conditions, an explanation
and alternative time slots.

## API Endpoints

| **Method** | **Endpoint** | **Description** |
| --- | --- | --- |
| GET | `/search` | Search cities |
| GET | `/weather` | Retrieve weather forecasts and activity recommendations |
| GET | `/docs` | Interactive API documentation |

## Project Structure

```text
horizon/
├── frontend/
│   ├── lib/
│   ├── android/
│   ├── ios/
│   ├── pubspec.yaml
│   └── pubspec.lock
│
├── backend/
│   ├── main.py
│   ├── weather_service.py
│   ├── recommendations.py
│   ├── schemas.py
│   ├── requirements.txt
│   ├── .env.example
│   └── tests/
│
├── screenshots/
│   ├── today.png
│   ├── forecast.png
│   └── planner.png
│
├── .gitignore
└── README.md
```

## Installation

Clone the repository:

```bash
git clone https://github.com/S-K-R-09/horizon.git
cd horizon
```

### Backend

Navigate to the backend directory:

```bash
cd backend
python -m venv .venv
```

Activate the virtual environment using Windows PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

Install the required dependencies:

```bash
pip install -r requirements.txt
```

Create a `.env` file using `.env.example` as a template
and configure your OpenWeather API key.

```env
OPENWEATHER_API_KEY=your_api_key_here
```

Start the FastAPI server:

```bash
python -m uvicorn main:app --reload
```

API documentation:

http://127.0.0.1:8000/docs

### Frontend

Open a separate terminal from the project root:

```bash
cd frontend
flutter pub get
flutter devices
flutter run
```

The default API base URL for Android emulator testing is:

```text
http://10.0.2.2:8000
```

## Security and Error Handling

- Environment-based API key configuration.
- Backend-side weather API integration.
- Sensitive configuration excluded from version control.
- Pydantic-based data validation.
- Network timeout and connectivity error handling.
- External API error and rate-limit response handling.
- Asynchronous weather data retrieval.

## Limitations

- Weather accuracy depends on the OpenWeather API.
- Forecasts are provided in three-hour intervals.
- Activity recommendations are estimates based on weather
  conditions and do not guarantee outdoor safety.
- Internet connectivity is required.

## Development Status

- Flutter frontend and FastAPI backend integration completed.
- Current weather and five-day forecast implemented.
- City search and location-specific forecasts implemented.
- Rule-based activity recommendation engine implemented.
- Android emulator execution verified.

---

Developed as a full-stack software engineering project.
