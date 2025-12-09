import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

/// Service responsible for fetching weather data.
///
/// Uses the OpenWeatherMap API to get current weather conditions for a specific city.
class WeatherService {
  /// Fetches current weather data for a given city.
  ///
  /// [cityName]: The name of the city to fetch weather for.
  /// [isCelsius]: If true, returns metric units; otherwise, imperial.
  ///
  /// Returns a Map containing the parsed JSON response from OpenWeatherMap.
  /// Throws an exception if the API key is invalid or city is not found.
  Future<Map<String, dynamic>> getWeather(
      String cityName, bool isCelsius) async {
    final unit = isCelsius ? 'metric' : 'imperial';
    final apiKey = AppConfig.openWeatherMapApiKey;

    // Use q={city name} for city-based search
    final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=$unit');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API Key');
      } else if (response.statusCode == 404) {
        throw Exception('City not found');
      } else {
        throw Exception('Weather unavailable (${response.statusCode})');
      }
    } catch (e) {
      // Pass through the exception message if it's one of ours, otherwise generic
      if (e.toString().contains('Invalid API Key') ||
          e.toString().contains('City not found')) {
        rethrow;
      }
      throw Exception('Failed to load weather: $e');
    }
  }
}
