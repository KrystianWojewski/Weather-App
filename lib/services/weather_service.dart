import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/current_weather.dart';
import '../models/forecast.dart';

abstract interface class WeatherService {
  Future<CurrentWeather> fetchCurrentWeather(String city);
  Future<List<ForecastItem>> fetchForecast(String city);
}

class OpenWeatherService implements WeatherService {
  static const String _apiKey = 'ee4d1f7ec369bdfa507da5dc69d1765b';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  @override
  Future<CurrentWeather> fetchCurrentWeather(String city) async {
    final uri = Uri.parse(
      '$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric&lang=pl',
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return CurrentWeather.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('Nie znaleziono miasta.');
    } else {
      throw Exception('Błąd pobierania aktualnej pogody.');
    }
  }

  @override
  Future<List<ForecastItem>> fetchForecast(String city) async {
    final uri = Uri.parse(
      '$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric&lang=pl',
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final list = data['list'] as List;
      return list.map((item) => ForecastItem.fromJson(item)).toList();
    } else if (response.statusCode == 404) {
      throw Exception('Nie znaleziono miasta.');
    } else {
      throw Exception('Błąd pobierania prognozy.');
    }
  }
}