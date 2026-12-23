
"""Weather-based activity recommendation engine."""

from datetime import datetime

ACTIVITIES = {
    "Walking": (24, 1.0, 2.0),
    "Cycling": (23, 1.2, 4.0),
    "Outdoor study": (24, 1.0, 2.0),
    "Drying clothes": (29, 1.5, 0.5),
    "College commute": (25, 1.1, 1.5),
}

PREFERRED_HOURS = {
    "Walking": [(6, 18)],
    "Cycling": [(6, 18)],
    "Outdoor study": [(8, 18)],
    "Drying clothes": [(9, 17)],
    "College commute": [(7, 10), (15, 18)],
}


def preferred_time(point, activity):
    time = datetime.strptime(point["time"], "%I:%M %p")
    hour = time.hour + time.minute / 60

    return any(
        start <= hour < end
        for start, end in PREFERRED_HOURS[activity]
    )


def explanation(point, target):
    reasons = []

    if point["rain"] <= 20:
        reasons.append("Low rain probability")
    elif point["rain"] >= 60:
        reasons.append("High rain probability")
    else:
        reasons.append("Moderate rain probability")

    if abs(point["temp"] - target) <= 4:
        reasons.append("Preferred temperature")
    else:
        reasons.append("Temperature outside preferred range")

    if point["wind"] <= 4:
        reasons.append("Light wind")
    else:
        reasons.append("Stronger wind")

    return ", ".join(reasons) + "."


def recommend(points, activity):
    target, rain_weight, wind_weight = ACTIVITIES[activity]

    groups = {}

    for p in points:
        if not preferred_time(p, activity):
            continue

        score = 100 - (
            rain_weight * p["rain"]
            + 3 * abs(p["temp"] - target)
            + wind_weight * p["wind"]
        )

        score = round(max(0, min(100, score)))

        recommendation = {
            **p,
            "score": score,
            "reason": explanation(p, target),
        }

        groups.setdefault(p["date"], []).append(recommendation)

    result = []

    for date in sorted(groups):
        ranked = sorted(
            groups[date],
            key=lambda p: (-p["score"], p["timestamp"])
        )

        result.extend(ranked[:3])

    return result
