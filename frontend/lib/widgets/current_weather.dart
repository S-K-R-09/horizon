
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../utils/weather_utils.dart';

class CurrentWeather extends StatelessWidget {
  final WeatherData weather;

  const CurrentWeather({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    final upcoming = weather.forecast.take(8).toList();

    double? low;
    double? high;

    if (upcoming.isNotEmpty) {
      low = upcoming.first.temp;
      high = upcoming.first.temp;

      for (final point in upcoming) {
        if (point.temp < low!) {
          low = point.temp;
        }

        if (point.temp > high!) {
          high = point.temp;
        }
      }
    }

    final isNight = weather.icon.endsWith('n');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isNight
              ? const [
                  Color(0xFF173A80),
                  Color(0xFF416DB5),
                ]
              : const [
                  Color(0xFF2456BD),
                  Color(0xFF77A9F5),
                ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperature.round()}°C',
                  style: const TextStyle(
                    fontSize: 52,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  capitalize(weather.description),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Feels like ${degrees(weather.feelsLike)}',
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),

                if (low != null && high != null) ...[
                  const SizedBox(height: 12),

                  Text(
                    upcoming.length == 8
                        ? 'Next 24h forecast'
                        : 'Upcoming forecast',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    '${degrees(low)} – ${degrees(high)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 8),

          WeatherIllustration(code: weather.icon),
        ],
      ),
    );
  }
}

class WeatherIllustration extends StatelessWidget {
  final String code;

  const WeatherIllustration({
    super.key,
    required this.code,
  });

  @override
  Widget build(BuildContext context) {
    final isNight = code.endsWith('n');

    final isClear = code.startsWith('01');

    final isPartlyCloudy =
        code.startsWith('02') ||
        code.startsWith('03');

    const cloudColor = Color(0xFFE6F1FF);
    const sunColor = Color(0xFFFFD35C);
    const moonColor = Color(0xFFFFE9A8);

    if (isClear) {
      return Icon(
        isNight
            ? Icons.nightlight_round
            : Icons.wb_sunny_rounded,
        color: isNight ? moonColor : sunColor,
        size: 94,
      );
    }

    if (isPartlyCloudy) {
      return SizedBox(
        width: 104,
        height: 104,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              child: Icon(
                isNight
                    ? Icons.nightlight_round
                    : Icons.wb_sunny_rounded,
                color: isNight ? moonColor : sunColor,
                size: 70,
              ),
            ),

            const Positioned(
              left: 0,
              bottom: 0,
              child: Icon(
                Icons.cloud_rounded,
                color: cloudColor,
                size: 94,
              ),
            ),
          ],
        ),
      );
    }

    return Icon(
      weatherIcon(code),
      color: cloudColor,
      size: 90,
    );
  }
}
