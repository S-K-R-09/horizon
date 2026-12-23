import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../utils/app_theme.dart';
import '../utils/weather_utils.dart';

class DailyForecast extends StatelessWidget {
  final DailyWeather day;
  final double min, max;
  const DailyForecast({super.key, required this.day, required this.min, required this.max});
  @override
  Widget build(BuildContext context) {
    final span = max > min ? max - min : 1.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
      decoration: panelDecoration(),
      child: Row(children: [
        SizedBox(width: 52, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(day.day, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(day.date.substring(5), style: const TextStyle(color: muted, fontSize: 12)),
        ])),
        const SizedBox(width: 8),
        Icon(weatherIcon(day.icon), color: weatherColor(day.icon), size: 31),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(capitalize(day.description), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text('Rain ${day.rain}%', style: const TextStyle(color: primaryBlue, fontSize: 12)),
        ])),
        const SizedBox(width: 8),
        SizedBox(width: 80, child: Column(children: [
          Text('${degrees(day.low)} – ${degrees(day.high)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, constraints) {
            final width = constraints.maxWidth;
            final left = ((day.low - min) / span).clamp(0.0, 1.0).toDouble() * width;
            final range = ((day.high - day.low) / span).clamp(0.0, 1.0).toDouble() * width;
            return SizedBox(height: 6, child: Stack(children: [
              Container(decoration: BoxDecoration(color: iceBlue, borderRadius: BorderRadius.circular(8))),
              Positioned(left: left, top: 0, bottom: 0,
                child: Container(width: range > 0 ? range : 2,
                  decoration: BoxDecoration(color: primaryBlue, borderRadius: BorderRadius.circular(8)))),
            ]));
          }),
        ])),
      ]),
    );
  }
}
