import 'package:flutter/material.dart';
import 'screens/weather_screen.dart';
import 'utils/app_theme.dart';

void main() => runApp(const Horizon());

class Horizon extends StatelessWidget {
  const Horizon({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Horizon',
    debugShowCheckedModeBanner: false,
    theme: horizonTheme(),
    home: const WeatherScreen(),
  );
}
