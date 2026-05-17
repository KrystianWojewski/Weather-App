class ForecastItem {
  final DateTime dateTime;
  final double minTemperature;
  final double maxTemperature;
  final String description;
  final String iconCode;

  ForecastItem({
    required this.dateTime,
    required this.minTemperature,
    required this.maxTemperature,
    required this.description,
    required this.iconCode,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    final main = json['main'];
    final weather = (json['weather'] as List).first;

    return ForecastItem(
      dateTime: DateTime.parse(json['dt_txt']),
      minTemperature: (main['temp_min'] as num).toDouble(),
      maxTemperature: (main['temp_max'] as num).toDouble(),
      description: weather['description'] ?? '',
      iconCode: weather['icon'] ?? '',
    );
  }
}

class DailyForecast {
  final String date;
  final double minTemperature;
  final double maxTemperature;
  final String description;
  final String iconCode;
  /// Wszystkie wpisy godzinowe z tego dnia — potrzebne do detail view
  final List<ForecastItem> hourlyItems;

  DailyForecast({
    required this.date,
    required this.minTemperature,
    required this.maxTemperature,
    required this.description,
    required this.iconCode,
    this.hourlyItems = const [],
  });
}