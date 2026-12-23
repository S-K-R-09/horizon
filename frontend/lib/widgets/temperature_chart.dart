import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../utils/app_theme.dart';
import '../utils/weather_utils.dart';
import 'hourlyforecast.dart';

class TemperatureChart extends StatelessWidget {
  final List<ForecastPoint> forecast;
  const TemperatureChart({super.key, required this.forecast});
  @override
  Widget build(BuildContext context) {
    final points = forecast.take(4).toList();
    if (points.isEmpty) return const Text('Forecast unavailable.');
    return Container(
      decoration: panelDecoration(), padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Upcoming forecast', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        SizedBox(height: 94, width: double.infinity,
            child: CustomPaint(painter: _TemperaturePainter(points))),
        Row(children: points.map((p) => Expanded(
          child: Hourlyforecast(time: p.time, icon: p.icon),
        )).toList()),
      ]),
    );
  }
}

// A small painter avoids introducing another dependency just for four points.
class _TemperaturePainter extends CustomPainter {
  final List<ForecastPoint> points;
  _TemperaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final values = points.map((p) => p.temp).toList();
    final low = values.reduce((a, b) => math.min(a, b));
    final high = values.reduce((a, b) => math.max(a, b));
    final span = math.max(high - low, 1.0);
    final bottom = size.height - 10;
    final coords = List.generate(values.length, (i) => Offset(
      size.width * (i + .5) / values.length,
      31 + (high - values[i]) / span * math.max(0.0, bottom - 43),
    ));
    final line = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (final p in coords.skip(1)) {
      line.lineTo(p.dx, p.dy);
    }
    final area = Path.from(line)..lineTo(coords.last.dx, bottom)
      ..lineTo(coords.first.dx, bottom)..close();
    canvas.drawPath(area, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0x552463C9), Color(0x002463C9)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(line, Paint()..color = primaryBlue..strokeWidth = 2.5
      ..style = PaintingStyle.stroke..strokeJoin = StrokeJoin.round);
    for (var i = 0; i < coords.length; i++) {
      final p = coords[i];
      canvas.drawCircle(p, 4, Paint()..color = primaryBlue);
      canvas.drawCircle(p, 2, Paint()..color = Colors.white);
      final label = TextPainter(
        text: TextSpan(text: degrees(values[i]), style: const TextStyle(
          color: navy, fontSize: 14, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(p.dx - label.width / 2, p.dy - 22));
    }
  }

  @override
  bool shouldRepaint(covariant _TemperaturePainter oldDelegate) => oldDelegate.points != points;
}
