import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/app_theme.dart';
import '../widgets/current_weather.dart';
import '../widgets/temperature_chart.dart';
import '../widgets/additional_info.dart';
import 'forecast_screen.dart';
import 'activity_screen.dart';
import 'search_screen.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final service = WeatherService();
  City? selectedCity;
  late Future<WeatherData> weatherData;
  int index = 0;

  @override
  void initState() {
    super.initState();
    weatherData = service.getCurrentWeather();
  }

  Future<void> refresh() async {
    final future = service.getCurrentWeather(city: selectedCity);
    setState(() => weatherData = future);
    try { await future; } catch (_) { /* FutureBuilder displays the error. */ }
  }

  Future<void> selectCity() async {
    final city = await Navigator.push<City>(context,
      MaterialPageRoute(builder: (_) => const SearchScreen()));
    if (city == null || !mounted) return;
    setState(() {
      selectedCity = city;
      weatherData = service.getCurrentWeather(city: city);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Horizon', style: TextStyle(color: primaryBlue,
        fontSize: 26, fontWeight: FontWeight.w800)),
      actions: [
        IconButton(onPressed: refresh, tooltip: 'Refresh', icon: const Icon(Icons.refresh)),
        IconButton(onPressed: selectCity, tooltip: 'Search city', icon: const Icon(Icons.search)),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index, onDestinationSelected: (value) => setState(() => index = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Today'),
        NavigationDestination(icon: Icon(Icons.calendar_today_outlined), label: 'Forecast'),
        NavigationDestination(icon: Icon(Icons.event_available_outlined), label: 'Plan'),
      ],
    ),
    body: FutureBuilder<WeatherData>(
      future: weatherData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Center(child: Padding(padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off, size: 55, color: muted),
              const SizedBox(height: 12),
              Text(snapshot.error?.toString().replaceFirst('Exception: ', '') ?? 'Weather unavailable.',
                textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: refresh, child: const Text('Try again')),
              TextButton(onPressed: selectCity, child: const Text('Search another city')),
            ])));
        }
        final weather = snapshot.data!;
        final pages = [
          _Today(weather: weather, city: selectedCity ?? weather.city, refresh: refresh, search: selectCity),
          ForecastScreen(daily: weather.daily),
          ActivityScreen(recommendations: weather.recommendations,todayDate: weather.todayDate,),
        ];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (index != 0) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text((selectedCity ?? weather.city).label, style: const TextStyle(color: muted))),
          Expanded(child: IndexedStack(index: index, children: pages)),
        ]);
      },
    ),
  );
}

class _Today extends StatelessWidget {
  final WeatherData weather;
  final City city;
  final Future<void> Function() refresh, search;
  const _Today({required this.weather, required this.city, required this.refresh, required this.search});
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: refresh,
    child: ListView(physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
        GestureDetector(onTap: search, child: Row(children: [
          const Icon(Icons.location_on, color: primaryBlue),
          const SizedBox(width: 6),
          Expanded(child: Text(city.label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
          const Icon(Icons.keyboard_arrow_down, color: muted),
        ])),
        const SizedBox(height: 14),
        CurrentWeather(weather: weather),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(12),
          decoration: panelDecoration(color: const Color(0xFFDCEAFF)),
          child: Row(children: [
            const Icon(Icons.umbrella_outlined, color: primaryBlue),
            const SizedBox(width: 10),
            Expanded(child: Text(weather.tip, style: const TextStyle(fontWeight: FontWeight.w500))),
          ])),
        const SizedBox(height: 12),
        TemperatureChart(forecast: weather.forecast),
        const SizedBox(height: 18),
        const Text('Weather details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: AdditionalInfo(icon: Icons.water_drop_outlined, label: 'Humidity', value: '${weather.humidity}%')),
          const SizedBox(width: 10),
          Expanded(child: AdditionalInfo(icon: Icons.air, label: 'Wind', value: '${weather.wind} m/s')),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: AdditionalInfo(icon: Icons.speed, label: 'Pressure', value: '${weather.pressure} hPa')),
          const SizedBox(width: 10),
          Expanded(child: AdditionalInfo(icon: Icons.umbrella_outlined, label: 'Next rain chance',
              value: weather.rain == null ? 'N/A' : '${weather.rain}%')),
        ]),
        const SizedBox(height: 12),
        Text('Updated ${weather.updated} · City local time', style: const TextStyle(color: muted, fontSize: 12)),
        const Text('Weather data: OpenWeather', style: TextStyle(color: muted, fontSize: 12)),
      ]),
  );
}
