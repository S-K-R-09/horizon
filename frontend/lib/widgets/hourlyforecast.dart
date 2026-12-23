import 'package:flutter/material.dart';
import '../utils/weather_utils.dart';
import '../utils/app_theme.dart';

class Hourlyforecast extends StatelessWidget {
  final String time, icon;
  const Hourlyforecast({super.key, required this.time, required this.icon});
  @override
  Widget build(BuildContext context) => Column(children: [
    Icon(weatherIcon(icon), color: weatherColor(icon), size: 27),
    const SizedBox(height: 4),
    Text(time, style: const TextStyle(fontSize: 12, color: muted)),
  ]);
}
