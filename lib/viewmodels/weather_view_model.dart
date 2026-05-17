import 'package:flutter/material.dart';
import '../models/current_weather.dart';
import '../models/forecast.dart';
import '../services/weather_service.dart';

class WeatherViewModel extends ChangeNotifier {
  final WeatherService weatherService;

  WeatherViewModel({required this.weatherService});

  CurrentWeather? currentWeather;
  List<DailyForecast> forecast = [];
  bool isLoading = false;
  String? errorMessage;
  String city = 'Gdansk';

  // Współrzędne ostatnio pobranego miasta – potrzebne do UV
  // double? _lastLat;
  // double? _lastLon;

  // Ulubione miasta
  final List<String> _favourites = [];
  List<String> get favourites => List.unmodifiable(_favourites);

  Future<bool> loadWeather() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final current = await weatherService.fetchCurrentWeather(city);
      final forecastItems = await weatherService.fetchForecast(city);

      currentWeather = current;
      forecast = _groupForecastByDay(forecastItems);

      // Pobierz koordynaty z odpowiedzi /weather żeby potem pobrać UV
      // OpenWeather zwraca 'coord' w /weather response
      // Pobieramy UV osobno
      // _fetchUvForCurrentCity();

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // /// Pobiera UV asynchronicznie (nie blokuje głównego ładowania)
  // void _fetchUvForCurrentCity() async {
  //   if (_lastLat == null || _lastLon == null) return;
  //   final uv = await weatherService.fetchUvIndex(_lastLat!, _lastLon!);
  //   if (uv != null && currentWeather != null) {
  //     currentWeather = currentWeather!.copyWith(uvIndex: uv);
  //     notifyListeners();
  //   }
  // }

  // /// Wywoływane przez WeatherService po pobraniu /weather — zapisuje koordynaty
  // void setCoordinates(double lat, double lon) {
  //   _lastLat = lat;
  //   _lastLon = lon;
  // }

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  void setCity(String newCity) {
    city = newCity;
    notifyListeners();
  }

  // ── Ulubione ──────────────────────────────────────────────────────────────

  bool isFavourite(String cityName) =>
      _favourites.any((c) => c.toLowerCase() == cityName.toLowerCase());

  void toggleFavourite(String cityName) {
    final idx = _favourites.indexWhere(
      (c) => c.toLowerCase() == cityName.toLowerCase(),
    );
    if (idx >= 0) {
      _favourites.removeAt(idx);
    } else {
      _favourites.add(cityName);
    }
    notifyListeners();
  }

  void removeFavourite(String cityName) {
    _favourites.removeWhere(
      (c) => c.toLowerCase() == cityName.toLowerCase(),
    );
    notifyListeners();
  }

  Future<bool> loadWeatherForCity(String targetCity) async {
    setCity(targetCity);
    return loadWeather();
  }

  // ── Grupowanie prognozy ───────────────────────────────────────────────────

  List<DailyForecast> _groupForecastByDay(List<ForecastItem> items) {
    final Map<String, List<ForecastItem>> grouped = {};

    for (final item in items) {
      final key =
          '${item.dateTime.year}-${item.dateTime.month.toString().padLeft(2, '0')}-${item.dateTime.day.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final keys = grouped.keys.toList()..sort();

    return keys.map((key) {
      final dayItems = grouped[key]!;
      final first = dayItems.first;

      double minTemp = dayItems.first.minTemperature;
      double maxTemp = dayItems.first.maxTemperature;

      for (final item in dayItems) {
        if (item.minTemperature < minTemp) minTemp = item.minTemperature;
        if (item.maxTemperature > maxTemp) maxTemp = item.maxTemperature;
      }

      return DailyForecast(
        date: key,
        minTemperature: minTemp,
        maxTemperature: maxTemp,
        description: first.description,
        iconCode: first.iconCode,
        hourlyItems: dayItems,
      );
    }).toList();
  }
}