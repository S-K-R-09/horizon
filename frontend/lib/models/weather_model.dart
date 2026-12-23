class City {
  final String name, state, country;
  final double lat, lon;
  const City(this.name, this.state, this.country, this.lat, this.lon);
  factory City.fromJson(Map<String, dynamic> j) => City(
      j['name'], j['state'] ?? '', j['country'] ?? '',
      (j['lat'] as num).toDouble(), (j['lon'] as num).toDouble());
  String get label => [name, state, country].where((s) => s.isNotEmpty).join(', ');
}

class ForecastPoint {
  final String date, time, condition, icon, reason;
  final double temp, wind;
  final int rain, score;

  const ForecastPoint(
    this.date,
    this.time,
    this.condition,
    this.icon,
    this.temp,
    this.wind,
    this.rain,
    this.score, [
    this.reason = '',
  ]);

  factory ForecastPoint.fromJson(Map<String, dynamic> j) =>
      ForecastPoint(
        j['date'],
        j['time'],
        j['condition'],
        j['icon'],
        (j['temp'] as num).toDouble(),
        (j['wind'] as num).toDouble(),
        j['rain'] as int,
        j['score'] as int? ?? 0,
        j['reason'] as String? ?? '',
      );
}


class DailyWeather {
  final String date, day, description, icon;
  final double low, high;
  final int rain;
  const DailyWeather(this.date, this.day, this.description, this.icon,
      this.low, this.high, this.rain);
  factory DailyWeather.fromJson(Map<String, dynamic> j) => DailyWeather(
      j['date'], j['day'], j['description'], j['icon'],
      (j['low'] as num).toDouble(), (j['high'] as num).toDouble(), j['rain']);
}

class WeatherData {
  final City city;
  final String todayDate;
  final double temperature, feelsLike, wind;
  final int humidity, pressure;
  final int? rain;
  final String description, icon, updated, tip;
  final List<ForecastPoint> forecast;
  final List<DailyWeather> daily;
  final Map<String, List<ForecastPoint>> recommendations;
  const WeatherData({
    required this.city, required this.temperature, required this.feelsLike,
    required this.wind, required this.humidity, required this.pressure,
    required this.rain, required this.description, required this.icon,
    required this.updated, required this.tip, required this.forecast,
    required this.daily, required this.recommendations,
    required this.todayDate,
  });

  factory WeatherData.fromJson(Map<String, dynamic> j) {
    final c = j['current'] as Map<String, dynamic>;
    List<ForecastPoint> parsePoints(dynamic values) => (values as List)
        .map((e) => ForecastPoint.fromJson(e as Map<String, dynamic>)).toList();
    final rec = j['recommendations'] as Map<String, dynamic>;
    return WeatherData(
      city: City.fromJson(j['location']),
      todayDate: j['today_date'],
      temperature: (c['temp'] as num).toDouble(),
      feelsLike: (c['feels_like'] as num).toDouble(),
      wind: (c['wind'] as num).toDouble(),
      humidity: c['humidity'], pressure: c['pressure'], rain: c['rain'],
      description: c['description'], icon: c['icon'], updated: c['updated'],
      tip: j['tip'], forecast: parsePoints(j['forecast']),
      daily: (j['daily'] as List).map((e) =>
          DailyWeather.fromJson(e as Map<String, dynamic>)).toList(),
      recommendations: rec.map((key, value) => MapEntry(key, parsePoints(value))),
    );
  }
}
