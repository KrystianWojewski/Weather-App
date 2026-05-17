import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherapp/models/current_weather.dart';
import 'package:weatherapp/models/forecast.dart';
import 'package:weatherapp/screens/forecast_screen.dart';
import 'package:weatherapp/screens/home_screen.dart';
import 'package:weatherapp/screens/search_city_screen.dart';
import 'package:weatherapp/services/weather_service.dart';
import 'package:weatherapp/viewmodels/weather_view_model.dart';

// ---------- Mock ----------

class MockWeatherService implements WeatherService {
  CurrentWeather? weatherToReturn;
  List<ForecastItem> forecastToReturn = [];
  Exception? exceptionToThrow;

  @override
  Future<CurrentWeather> fetchCurrentWeather(String city) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return weatherToReturn!;
  }

  @override
  Future<List<ForecastItem>> fetchForecast(String city) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return forecastToReturn;
  }
}

// ---------- Helper ----------

CurrentWeather _testWeather() => CurrentWeather(
      cityName: 'Gdansk',
      country: 'PL',
      temperature: 18.0,
      feelsLike: 16.0,
      minTemperature: 13.0,
      maxTemperature: 23.0,
      description: 'słonecznie',
      iconCode: '01d',
      humidity: 50,
      windSpeed: 2.0,
      pressure: 1013,
    );

Widget _wrap(Widget child) => MaterialApp(home: child);

// ---------- Tests ----------

void main() {
  late MockWeatherService mockService;
  late WeatherViewModel viewModel;

  setUp(() {
    mockService = MockWeatherService();
    viewModel = WeatherViewModel(weatherService: mockService);
  });

  // ── Stan ładowania ─────────────────────────────────────────────────────────

  group('HomeScreen – stan ładowania', () {
    testWidgets('pokazuje CircularProgressIndicator gdy isLoading=true i brak danych',
        (tester) async {
      viewModel.isLoading = true;

      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  // ── Stan sukcesu ───────────────────────────────────────────────────────────

  group('HomeScreen – stan sukcesu', () {
    setUp(() {
      mockService.weatherToReturn = _testWeather();
      mockService.forecastToReturn = [];
    });

    testWidgets('wyświetla nazwę miasta i kraj', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.text('Gdansk, PL'), findsOneWidget);
    });

    testWidgets('wyświetla temperaturę', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.text('18°C'), findsOneWidget);
    });

    testWidgets('wyświetla opis pogody', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.text('słonecznie'), findsOneWidget);
    });

    testWidgets('wyświetla wilgotność', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.textContaining('50%'), findsOneWidget);
    });

    testWidgets('wyświetla prędkość wiatru', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.textContaining('2.0 m/s'), findsOneWidget);
    });

    testWidgets('wyświetla ciśnienie atmosferyczne', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.textContaining('1013'), findsOneWidget);
    });

    testWidgets('wyświetla temperaturę odczuwalną', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.text('16°C'), findsOneWidget);
    });

    testWidgets('przycisk "Zmień miasto" (ikona lupy) jest widoczny', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.search), findsOneWidget);
    });
  });

  // ── Stan błędu (brak danych) ───────────────────────────────────────────────

  group('HomeScreen – stan błędu bez poprzednich danych', () {
    setUp(() {
      mockService.exceptionToThrow = Exception('Nie znaleziono miasta.');
    });

    testWidgets('wyświetla ikonę błędu', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('wyświetla komunikat błędu', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.textContaining('Nie znaleziono'), findsOneWidget);
    });

    testWidgets('wyświetla przycisk "Spróbuj ponownie"', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      expect(find.text('Spróbuj ponownie'), findsOneWidget);
    });
  });

  // ── Błąd przy istniejących danych ─────────────────────────────────────────

  group('HomeScreen – błąd przy istniejących danych', () {
    testWidgets('pokazuje czerwony banner z błędem, ale dane nadal widoczne',
        (tester) async {
      mockService.weatherToReturn = _testWeather();
      mockService.forecastToReturn = [];
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      mockService.exceptionToThrow = Exception('Brak internetu');
      await viewModel.loadWeather();
      await tester.pump();

      expect(find.textContaining('Brak internetu'), findsOneWidget);
      expect(find.text('Gdansk, PL'), findsOneWidget);
    });
  });

  // ── Nawigacja ──────────────────────────────────────────────────────────────

  group('HomeScreen – nawigacja', () {
    setUp(() {
      mockService.weatherToReturn = _testWeather();
      mockService.forecastToReturn = [];
    });

    testWidgets('ikona lupy otwiera SearchCityScreen', (tester) async {
      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      expect(find.byType(SearchCityScreen), findsOneWidget);
    });
  });

  // ── SearchCityScreen ───────────────────────────────────────────────────────

  group('SearchCityScreen', () {
    testWidgets('wyświetla pole tekstowe', (tester) async {
      await tester.pumpWidget(_wrap(SearchCityScreen(viewModel: viewModel)));

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('pokazuje błąd walidacji gdy pole jest puste', (tester) async {
      await tester.pumpWidget(_wrap(SearchCityScreen(viewModel: viewModel)));

      await tester.tap(find.text('Pobierz pogodę'));
      await tester.pump();

      expect(find.text('Wpisz nazwę miasta'), findsAtLeastNWidgets(1));
    });

    testWidgets('wraca do HomeScreen po poprawnym wyszukiwaniu', (tester) async {
      mockService.weatherToReturn = _testWeather();

      await tester.pumpWidget(_wrap(HomeScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Warszawa');
      await tester.tap(find.text('Pobierz pogodę'));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('pokazuje błąd gdy miasto nie istnieje', (tester) async {
      mockService.exceptionToThrow = Exception('Nie znaleziono miasta.');

      await tester.pumpWidget(_wrap(SearchCityScreen(viewModel: viewModel)));

      await tester.enterText(find.byType(TextField), 'XYZNieIstnieje');
      await tester.tap(find.text('Pobierz pogodę'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Nie znaleziono'), findsOneWidget);
    });
  });

  // ── ForecastScreen ─────────────────────────────────────────────────────────

  group('ForecastScreen', () {
    testWidgets('wyświetla listę dni prognozy', (tester) async {
      viewModel.forecast = [
        DailyForecast(
          date: '2026-05-15',
          minTemperature: 12.0,
          maxTemperature: 20.0,
          description: 'zachmurzenie',
          iconCode: '03d',
        ),
        DailyForecast(
          date: '2026-05-16',
          minTemperature: 10.0,
          maxTemperature: 18.0,
          description: 'deszcz',
          iconCode: '10d',
        ),
      ];

      await tester.pumpWidget(_wrap(ForecastScreen(viewModel: viewModel)));

      // ForecastScreen formatuje daty na polskie nazwy — sprawdzamy opisy
      expect(find.text('zachmurzenie'), findsOneWidget);
      expect(find.text('deszcz'), findsOneWidget);
    });

    testWidgets('wyświetla temperaturę max dla dnia', (tester) async {
      viewModel.forecast = [
        DailyForecast(
          date: '2026-05-15',
          minTemperature: 12.0,
          maxTemperature: 20.0,
          description: 'zachmurzenie',
          iconCode: '03d',
        ),
      ];

      await tester.pumpWidget(_wrap(ForecastScreen(viewModel: viewModel)));

      expect(find.text('20°C'), findsOneWidget);
      expect(find.text('12°C'), findsOneWidget);
    });

    testWidgets('wyświetla pusty ekran gdy brak prognozy', (tester) async {
      viewModel.forecast = [];
      await tester.pumpWidget(_wrap(ForecastScreen(viewModel: viewModel)));

      expect(find.byType(ListTile), findsNothing);
    });
  });
}