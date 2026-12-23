import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  // Android emulator: 10.0.2.2. For a physical phone, pass the PC's LAN IP.
  static const baseUrl = String.fromEnvironment('API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8000');

  Future<dynamic> _get(String path, Map<String, String> query) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw Exception('Request timed out. Try again.');
    } on http.ClientException {
      throw Exception('Cannot reach Horizon backend. Check your connection.');
    }
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      throw Exception('Invalid response from the server.');
    }
    if (response.statusCode != 200) {
      throw Exception(body is Map && body['detail'] is String
          ? body['detail'] : 'Request failed. Try again.');
    }
    return body;
  }

  Future<WeatherData> getCurrentWeather({City? city}) async {
    final query = city == null ? {'city': 'Mysuru,IN'} : {
      'lat': city.lat.toString(), 'lon': city.lon.toString(), 'name': city.name,
    };
    final data = WeatherData.fromJson(await _get('/weather', query));
    // Preserve the chosen location label from the geocoder.
    return data;
  }

  Future<List<City>> searchCities(String city) async {
    final data = await _get('/search', {'city': city});
    return (data as List).map((e) => City.fromJson(e)).toList();
  }
}
