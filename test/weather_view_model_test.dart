import 'package:flutter_test/flutter_test.dart';
import 'package:weatherapp/models/current_weather.dart';
import 'package:weatherapp/models/forecast.dart';
import 'package:weatherapp/services/weather_service.dart';
import 'package:weatherapp/viewmodels/weather_view_model.dart';

// ---------- Mock ----------

class MockWeatherService implements WeatherService {
  CurrentWeather? weatherToReturn;
  List<ForecastItem>? forecastToReturn;
  Exception? exceptionToThrow;

  @override
  Future<CurrentWeather> fetchCurrentWeather(String city) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return weatherToReturn!;
  }

  @override
  Future<List<ForecastItem>> fetchForecast(String city) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return forecastToReturn!;
  }
}

// ---------- Helpers ----------

CurrentWeather _makeWeather({String city = 'Gdansk'}) => CurrentWeather(
      cityName: city,
      country: 'PL',
      temperature: 20.0,
      feelsLike: 18.0,
      minTemperature: 15.0,
      maxTemperature: 25.0,
      description: 'słonecznie',
      iconCode: '01d',
      humidity: 60,
      windSpeed: 3.5,
      pressure: 1013,
    );

List<ForecastItem> _makeForecastItems() => [
      ForecastItem(
        dateTime: DateTime(2026, 5, 15, 12),
        minTemperature: 14.0,
        maxTemperature: 22.0,
        description: 'zachmurzenie',
        iconCode: '03d',
      ),
      ForecastItem(
        dateTime: DateTime(2026, 5, 15, 18),
        minTemperature: 12.0,
        maxTemperature: 20.0,
        description: 'deszcz',
        iconCode: '10d',
      ),
      ForecastItem(
        dateTime: DateTime(2026, 5, 16, 12),
        minTemperature: 10.0,
        maxTemperature: 18.0,
        description: 'słonecznie',
        iconCode: '01d',
      ),
    ];

// ---------- Tests ----------

void main() {
  late MockWeatherService mockService;
  late WeatherViewModel viewModel;

  setUp(() {
    mockService = MockWeatherService();
    viewModel = WeatherViewModel(weatherService: mockService);
  });

  // ── Stan początkowy ────────────────────────────────────────────────────────

  group('Stan początkowy', () {
    test('domyślne miasto to Gdansk', () {
      expect(viewModel.city, equals('Gdansk'));
    });

    test('currentWeather jest null przed załadowaniem', () {
      expect(viewModel.currentWeather, isNull);
    });

    test('isLoading jest false przed załadowaniem', () {
      expect(viewModel.isLoading, isFalse);
    });

    test('errorMessage jest null przed załadowaniem', () {
      expect(viewModel.errorMessage, isNull);
    });

    test('lista forecast jest pusta przed załadowaniem', () {
      expect(viewModel.forecast, isEmpty);
    });
  });

  // ── loadWeather – sukces ───────────────────────────────────────────────────

  group('loadWeather – sukces', () {
    setUp(() {
      mockService.weatherToReturn = _makeWeather();
      mockService.forecastToReturn = _makeForecastItems();
    });

    test('zwraca true gdy dane pobrane poprawnie', () async {
      final result = await viewModel.loadWeather();
      expect(result, isTrue);
    });

    test('ustawia currentWeather po sukcesie', () async {
      await viewModel.loadWeather();
      expect(viewModel.currentWeather, isNotNull);
      expect(viewModel.currentWeather!.cityName, equals('Gdansk'));
    });

    test('ustawia forecast po sukcesie', () async {
      await viewModel.loadWeather();
      expect(viewModel.forecast, isNotEmpty);
    });

    test('isLoading jest false po zakończeniu', () async {
      await viewModel.loadWeather();
      expect(viewModel.isLoading, isFalse);
    });

    test('errorMessage jest null po sukcesie', () async {
      await viewModel.loadWeather();
      expect(viewModel.errorMessage, isNull);
    });
  });

  // ── loadWeather – błąd ────────────────────────────────────────────────────

  group('loadWeather – błąd', () {
    setUp(() {
      mockService.exceptionToThrow = Exception('Nie znaleziono miasta.');
    });

    test('zwraca false gdy API rzuca wyjątek', () async {
      final result = await viewModel.loadWeather();
      expect(result, isFalse);
    });

    test('ustawia errorMessage gdy błąd', () async {
      await viewModel.loadWeather();
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.errorMessage, contains('Nie znaleziono miasta.'));
    });

    test('isLoading jest false po błędzie', () async {
      await viewModel.loadWeather();
      expect(viewModel.isLoading, isFalse);
    });

    test('nie czyści poprzednich danych przy kolejnym błędzie', () async {
      mockService.exceptionToThrow = null;
      mockService.weatherToReturn = _makeWeather();
      mockService.forecastToReturn = _makeForecastItems();
      await viewModel.loadWeather();

      mockService.exceptionToThrow = Exception('Brak internetu');
      mockService.weatherToReturn = null;
      mockService.forecastToReturn = null;
      await viewModel.loadWeather();

      expect(viewModel.currentWeather, isNotNull);
    });
  });

  // ── setCity ────────────────────────────────────────────────────────────────

  group('setCity', () {
    test('zmienia nazwę miasta', () {
      viewModel.setCity('Warszawa');
      expect(viewModel.city, equals('Warszawa'));
    });

    test('powiadamia listenerów po zmianie miasta', () {
      bool notified = false;
      viewModel.addListener(() => notified = true);
      viewModel.setCity('Kraków');
      expect(notified, isTrue);
    });
  });

  // ── clearError ─────────────────────────────────────────────────────────────

  group('clearError', () {
    test('czyści errorMessage', () async {
      mockService.exceptionToThrow = Exception('błąd');
      await viewModel.loadWeather();
      expect(viewModel.errorMessage, isNotNull);

      viewModel.clearError();
      expect(viewModel.errorMessage, isNull);
    });

    test('powiadamia listenerów po wyczyszczeniu błędu', () async {
      mockService.exceptionToThrow = Exception('błąd');
      await viewModel.loadWeather();

      bool notified = false;
      viewModel.addListener(() => notified = true);
      viewModel.clearError();
      expect(notified, isTrue);
    });
  });

  // ── ulubione ──────────────────────────────────────────────────────────────

  group('ulubione', () {
    test('isFavourite zwraca false dla nowego miasta', () {
      expect(viewModel.isFavourite('Gdansk'), isFalse);
    });

    test('toggleFavourite dodaje miasto do ulubionych', () {
      viewModel.toggleFavourite('Gdansk');
      expect(viewModel.isFavourite('Gdansk'), isTrue);
    });

    test('toggleFavourite usuwa już dodane miasto', () {
      viewModel.toggleFavourite('Gdansk');
      viewModel.toggleFavourite('Gdansk');
      expect(viewModel.isFavourite('Gdansk'), isFalse);
    });

    test('removeFavourite usuwa miasto z listy', () {
      viewModel.toggleFavourite('Gdansk');
      viewModel.removeFavourite('Gdansk');
      expect(viewModel.isFavourite('Gdansk'), isFalse);
    });

    test('favourites jest niemodyfikowalną listą', () {
      expect(() => (viewModel.favourites as List).add('test'),
          throwsUnsupportedError);
    });
  });

  // ── grupowanie prognozy po dniach ──────────────────────────────────────────

  group('grupowanie prognozy po dniach', () {
    test('scala wiele wpisów z tego samego dnia w jeden DailyForecast', () async {
      mockService.weatherToReturn = _makeWeather();
      mockService.forecastToReturn = _makeForecastItems();
      await viewModel.loadWeather();
      expect(viewModel.forecast.length, equals(2));
    });

    test('wybiera najniższą minTemperature z dnia', () async {
      mockService.weatherToReturn = _makeWeather();
      mockService.forecastToReturn = _makeForecastItems();
      await viewModel.loadWeather();

      final day = viewModel.forecast.first;
      expect(day.minTemperature, equals(12.0));
    });

    test('wybiera najwyższą maxTemperature z dnia', () async {
      mockService.weatherToReturn = _makeWeather();
      mockService.forecastToReturn = _makeForecastItems();
      await viewModel.loadWeather();

      final day = viewModel.forecast.first;
      expect(day.maxTemperature, equals(22.0));
    });

    test('prognoza jest posortowana rosnąco po dacie', () async {
      mockService.weatherToReturn = _makeWeather();
      mockService.forecastToReturn = _makeForecastItems();
      await viewModel.loadWeather();

      final dates = viewModel.forecast.map((f) => f.date).toList();
      final sorted = [...dates]..sort();
      expect(dates, equals(sorted));
    });

    test('hourlyItems zawiera wszystkie wpisy godzinowe z dnia', () async {
      mockService.weatherToReturn = _makeWeather();
      mockService.forecastToReturn = _makeForecastItems();
      await viewModel.loadWeather();

      final day = viewModel.forecast.first; // 2026-05-15 — 2 wpisy
      expect(day.hourlyItems.length, equals(2));
    });
  });

  // ── parsowanie CurrentWeather.fromJson ────────────────────────────────────

  group('CurrentWeather.fromJson', () {
    final json = {
      'name': 'Gdansk',
      'sys': {'country': 'PL'},
      'main': {
        'temp': 21.3,
        'feels_like': 19.5,
        'temp_min': 16.0,
        'temp_max': 26.5,
        'humidity': 55,
        'pressure': 1015,
      },
      'weather': [
        {'description': 'bezchmurnie', 'icon': '01d'}
      ],
      'wind': {'speed': 4.2},
    };

    test('poprawnie parsuje cityName', () {
      expect(CurrentWeather.fromJson(json).cityName, equals('Gdansk'));
    });

    test('poprawnie parsuje temperaturę', () {
      expect(CurrentWeather.fromJson(json).temperature, equals(21.3));
    });

    test('poprawnie parsuje feelsLike', () {
      expect(CurrentWeather.fromJson(json).feelsLike, equals(19.5));
    });

    test('poprawnie parsuje humidity', () {
      expect(CurrentWeather.fromJson(json).humidity, equals(55));
    });

    test('poprawnie parsuje pressure', () {
      expect(CurrentWeather.fromJson(json).pressure, equals(1015));
    });

    test('poprawnie parsuje iconCode', () {
      expect(CurrentWeather.fromJson(json).iconCode, equals('01d'));
    });

    test('poprawnie parsuje windSpeed', () {
      expect(CurrentWeather.fromJson(json).windSpeed, equals(4.2));
    });
  });

  // ── parsowanie ForecastItem.fromJson ──────────────────────────────────────

  group('ForecastItem.fromJson', () {
    final json = {
      'dt_txt': '2026-05-16 12:00:00',
      'main': {'temp_min': 13.0, 'temp_max': 19.5},
      'weather': [
        {'description': 'deszcz', 'icon': '10d'}
      ],
    };

    test('poprawnie parsuje dateTime', () {
      expect(ForecastItem.fromJson(json).dateTime, equals(DateTime(2026, 5, 16, 12)));
    });

    test('poprawnie parsuje minTemperature', () {
      expect(ForecastItem.fromJson(json).minTemperature, equals(13.0));
    });

    test('poprawnie parsuje maxTemperature', () {
      expect(ForecastItem.fromJson(json).maxTemperature, equals(19.5));
    });

    test('poprawnie parsuje description', () {
      expect(ForecastItem.fromJson(json).description, equals('deszcz'));
    });
  });
}