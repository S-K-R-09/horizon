import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../widgets/daily_forecast.dart';
import '../utils/app_theme.dart';

class ForecastScreen extends StatelessWidget {
  final List<DailyWeather> daily;
  const ForecastScreen({super.key, required this.daily});
  @override
  Widget build(BuildContext context) {
    if (daily.isEmpty) return const Center(child: Text('Forecast unavailable.'));
    final min = daily.map((d) => d.low).reduce((a,b) => math.min(a,b));
    final max = daily.map((d) => d.high).reduce((a,b) => math.max(a,b));
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('5-day forecast', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      const Text('Ranges from available 3-hour forecasts.', style: TextStyle(color: muted)),
      const SizedBox(height: 16),
      ...daily.map((day) => DailyForecast(day: day, min: min, max: max)),
    ]);
  }
}
