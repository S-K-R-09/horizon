

\# Horizon — Smart Weather and Activity Planning System



\*\*Beyond the forecast.\*\*



!\[Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter\&logoColor=white)

!\[Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart\&logoColor=white)

!\[Python](https://img.shields.io/badge/Python-3776AB?logo=python\&logoColor=white)

!\[FastAPI](https://img.shields.io/badge/FastAPI-009688?logo=fastapi\&logoColor=white)



\## Overview



Horizon is a full-stack weather and activity planning

application built using Flutter and FastAPI.



Beyond displaying weather forecasts, Horizon helps users

plan outdoor activities by recommending suitable time

slots based on temperature, rain probability and wind speed.



The application integrates the OpenWeather API with a

custom rule-based recommendation engine to transform

weather data into practical insights.



\## Screenshots



<p align="center">

&#x20; <img src="screenshots/today.png" width="30%" />

&#x20; <img src="screenshots/forecast.png" width="30%" />

&#x20; <img src="screenshots/planner.png" width="30%" />

</p>



<p align="center">

&#x20; Today \&nbsp; | \&nbsp; Forecast \&nbsp; | \&nbsp; Activity Planner

</p>



\## Features



\### Current Weather



\- Current temperature and feels-like temperature

\- Upcoming 24-hour temperature range

\- Humidity, atmospheric pressure and wind speed

\- Rain probability

\- Day and night weather illustrations

\- Weather-based tips



\### Weather Forecast



\- Five-day weather forecast

\- Three-hour temperature visualization

\- Forecast temperature ranges

\- Weather conditions and rain probability



\### City Search



\- Search cities using the OpenWeather Geocoding API

\- Location-specific weather forecasts

\- City-local date and time handling



\### Smart Activity Planner



Recommends suitable time slots for:



\- Walking

\- Cycling

\- Outdoor study

\- Drying clothes

\- College commute



Each recommendation includes:



\- Suitability score out of 100

\- Recommended time slot

\- Temperature

\- Rain probability

\- Wind speed

\- Explanation of the recommendation

\- Alternative time slots



\## Technology Stack



| Layer | Technology |

|-------|------------|

| Frontend | Flutter, Dart |

| Backend | Python, FastAPI |

| State Management | setState, FutureBuilder |

| Networking | HTTP, HTTPX |

| Data Validation | Pydantic |

| Weather Provider | OpenWeather API |

| API Architecture | REST API |

| Version Control | Git, GitHub |



\## System Architecture



```mermaid

flowchart TD

&#x20;   A\[Flutter Application] <-->|REST API / JSON| B\[FastAPI Backend]

&#x20;   B <-->|HTTP Requests| C\[OpenWeather API]

&#x20;   B --> D\[Weather Data Processing]

&#x20;   D --> E\[Activity Recommendation Engine]

&#x20;   E --> B

```



The Flutter frontend communicates with the FastAPI

backend through REST endpoints.



The backend retrieves current weather and forecast

data from OpenWeather, processes the response and

generates activity recommendations.



The API key is stored on the backend rather than

embedded in the mobile application.



\## Recommendation Algorithm



Horizon uses a rule-based weighted scoring algorithm

to evaluate upcoming forecast periods.



The algorithm considers:



\- Rain probability

\- Temperature suitability

\- Wind speed

\- Activity-specific preferred hours



The general scoring formula is:



```text

Score = 100

&#x20;       - Rain Penalty

&#x20;       - Temperature Penalty

&#x20;       - Wind Penalty

```



Different activities use different preferred

temperatures and penalty weights.



Scores are restricted to the range of 0 to 100.



Forecast periods are ranked according to their

suitability scores, and the highest-ranked periods

are presented as recommendations.



This is a deterministic recommendation system,

not a machine learning model.



\## Project Structure



```text

horizon-weather/

├── frontend/

│   ├── lib/

│   ├── android/

│   ├── ios/

│   ├── pubspec.yaml

│   └── pubspec.lock

│

├── backend/

│   ├── main.py

│   ├── weather\_service.py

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



\## Getting Started



\### Prerequisites



\- Flutter SDK

\- Python 3.10 or above

\- Android Studio or Android emulator

\- OpenWeather API key

\- Git



\### 1. Clone the Repository



```bash

git clone https://github.com/S-K-R-09/horizon.git

cd horizon```



\### 2. Backend Setup



Navigate to the backend directory:



```bash

cd backend

```



Create a virtual environment:



```bash

python -m venv .venv

```



Activate the virtual environment on Windows PowerShell:



```powershell

.\\.venv\\Scripts\\Activate.ps1

```



Install the required dependencies:



```bash

pip install -r requirements.txt

```



Create a `.env` file using `.env.example` as a template.



```env

OPENWEATHER\_API\_KEY=your\_api\_key\_here

```



Start the FastAPI server:



```bash

python -m uvicorn main:app --reload

```



The backend runs at:



```text

http://127.0.0.1:8000

```



Interactive API documentation:



```text

http://127.0.0.1:8000/docs

```



\### 3. Frontend Setup



Open another terminal from the project root:



```bash

cd frontend

flutter pub get

flutter run

```



The default backend URL for the Android emulator is:



```text

http://10.0.2.2:8000

```



For a physical device, use the computer's LAN IP

address and ensure both devices are connected to

the same network.



Start the backend with:



```bash

python -m uvicorn main:app --host 0.0.0.0 --port 8000

```



Run Flutter with:



```bash

flutter run --dart-define=API\_BASE\_URL=http://YOUR\_LAN\_IP:8000

```



\## API Endpoints



| Method | Endpoint | Description |

|--------|----------|-------------|

| GET | /search?city=Mysuru | Search for cities |

| GET | /weather?city=Mysuru,IN | Retrieve weather and recommendations |

| GET | /weather?lat=12.30\&lon=76.65 | Retrieve weather using coordinates |

| GET | /docs | Interactive API documentation |



\## Error Handling



The application handles:



\- Invalid city searches

\- Network connectivity failures

\- Request timeouts

\- Weather provider errors

\- API rate limits

\- Missing API key configuration

\- Invalid weather provider responses



\## Security



\- API keys are stored in backend environment variables.

\- Sensitive configuration files are excluded from Git.

\- The frontend communicates with the FastAPI backend.

\- Pydantic models validate structured API responses.



\## Limitations



\- Weather accuracy depends on the external weather provider.

\- Forecasts are available in three-hour intervals.

\- Daily temperature ranges are based on available

&#x20; forecast samples.

\- Activity recommendations are estimates and do not

&#x20; guarantee suitable or safe outdoor conditions.

\- Internet connectivity is required.



\## Author



\*\*Sai Krishna Reddy\*\*



\## Acknowledgements



\- Flutter

\- FastAPI

\- OpenWeather

\- Python

\- Dart



\---



\*\*Horizon — Beyond the forecast.\*\*



