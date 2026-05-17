# WeatherApp 🌤️

Aplikacja mobilna wyświetlająca aktualną pogodę oraz prognozę na kolejne dni.
Zrealizowana w technologii Flutter z wykorzystaniem publicznego API OpenWeatherMap.

## Zespół projektowy

| Imię i nazwisko | Odpowiedzialność |
|---|---|
| Michał Kwitek | Warstwa sieciowa (API, networking), modele danych, integracja API |
| Krystian Wojewski | Interfejs użytkownika, obsługa stanów (loading/error/success), testy jednostkowe |
| Igor Szafalowicz | Architektura MVVM (ViewModel, serwisy), system ulubionych miast, nowe endpointy i modele, testy widget |

## Funkcjonalności

1. Wyświetlanie aktualnej temperatury, opisu pogody i ikony dla wybranego miasta
2. Szczegółowe dane: odczuwalna temperatura, wilgotność, prędkość wiatru, ciśnienie atmosferyczne
3. Zmiana miasta przez wyszukiwarkę z walidacją
4. Prognoza pogody na kolejne 5 dni z ikonami i temperaturami (min/max)
5. Szczegółowy widok dnia z prognozą godzinową (co 3h) — tap na dzień w liście
6. Ulubione miasta — dodawanie/usuwanie przez przycisk ★, szybkie przełączanie
7. Obsługa stanów: ładowanie, sukces, błąd (z możliwością ponowienia)

## Architektura

Projekt oparty o wzorzec **MVVM** (Model–View–ViewModel):

```
lib/
├── models/
│   ├── current_weather.dart     # Model aktualnej pogody
│   └── forecast.dart            # ForecastItem, DailyForecast
├── services/
│   └── weather_service.dart     # Interfejs + implementacja HTTP (OpenWeather)
├── viewmodels/
│   └── weather_view_model.dart  # Logika biznesowa, stan, ulubione
├── screens/
│   ├── home_screen.dart         # Ekran główny (pogoda + kafelki szczegółów)
│   ├── forecast_screen.dart     # Lista prognoz na 5 dni
│   ├── forecast_detail_screen.dart # Szczegóły dnia z prognozą godzinową
│   ├── favourites_screen.dart   # Ulubione miasta
│   └── search_city_screen.dart  # Wyszukiwanie miasta
└── widgets/
    ├── weather_icon.dart         # Reużywalny widget ikony pogodowej
    └── detail_tile.dart          # Reużywalny kafelek z ikoną i wartością
```

## Technologie

- **Flutter** 3.x / **Dart** 3.x
- **http** ^1.2.1 — zapytania sieciowe
- **OpenWeatherMap API** — źródło danych pogodowych

## Wymagania

- Flutter SDK ≥ 3.11.4
- Android SDK lub iOS Simulator (do uruchamiania na emulatorze)
- Klucz API OpenWeatherMap (darmowy plan wystarczy)

## Instrukcja uruchomienia

### 1. Klonowanie repozytorium

```bash
git clone https://github.com/<twoj-login>/weatherapp.git
cd weatherapp
```

### 2. Instalacja zależności

```bash
flutter pub get
```

### 3. Klucz API

Otwórz plik `lib/services/weather_service.dart` i wpisz swój klucz API:

```dart
static const String _apiKey = 'TWOJ_KLUCZ_API';
```

Klucz możesz uzyskać bezpłatnie na [openweathermap.org](https://openweathermap.org/api) po rejestracji.

### 4. Uruchomienie aplikacji

```bash
# Sprawdź dostępne urządzenia
flutter devices

# Uruchom na wybranym urządzeniu
flutter run

# Uruchom w przeglądarce (web)
flutter run -d chrome
```

### 5. Uruchomienie testów

```bash
# Wszystkie testy
flutter test

# Tylko testy jednostkowe
flutter test test/weather_view_model_test.dart

# Tylko testy widget
flutter test test/home_screen_test.dart
```

## API — użyte endpointy

Bazowy URL: `https://api.openweathermap.org/data/2.5`

| Endpoint | Metoda | Opis |
|---|---|---|
| `/weather?q={city}&appid={key}&units=metric&lang=pl` | GET | Aktualna pogoda |
| `/forecast?q={city}&appid={key}&units=metric&lang=pl` | GET | Prognoza 5 dni (co 3h) |

## Nawigacja

```
TabBar
├── Pogoda (HomeScreen)
│   └── → Wyszukiwanie (SearchCityScreen)
├── Prognoza (ForecastScreen)
│   └── → Szczegóły dnia (ForecastDetailScreen)
└── Ulubione (FavouritesScreen)
    └── → Pogoda (przełączenie zakładki po tapnięciu miasta)
```