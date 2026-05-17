import 'package:flutter/material.dart';
import '../models/forecast.dart';
import '../widgets/weather_icon.dart';

/// Widok szczegółowy konkretnego dnia prognozy.
/// Pokazuje prognozę godzinową (co 3h) dla wybranego dnia.
class ForecastDetailScreen extends StatelessWidget {
  final DailyForecast day;

  const ForecastDetailScreen({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_formatDate(day.date)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Karta podsumowania dnia
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    WeatherIcon(iconCode: day.iconCode, size: 80),
                    const SizedBox(height: 8),
                    Text(
                      day.description,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _TempBadge(
                          label: 'Min',
                          temp: day.minTemperature,
                          color: Colors.blueGrey,
                        ),
                        const SizedBox(width: 24),
                        _TempBadge(
                          label: 'Max',
                          temp: day.maxTemperature,
                          color: Colors.orange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Prognoza godzinowa
            if (day.hourlyItems.isNotEmpty) ...[
              Text(
                'Prognoza godzinowa',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...day.hourlyItems.map((item) => _HourlyRow(item: item)),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      const weekdays = [
        'Poniedziałek', 'Wtorek', 'Środa', 'Czwartek',
        'Piątek', 'Sobota', 'Niedziela',
      ];
      const months = [
        'stycznia', 'lutego', 'marca', 'kwietnia', 'maja', 'czerwca',
        'lipca', 'sierpnia', 'września', 'października', 'listopada', 'grudnia',
      ];
      return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
    } catch (_) {
      return dateStr;
    }
  }
}

class _TempBadge extends StatelessWidget {
  final String label;
  final double temp;
  final Color color;

  const _TempBadge({
    required this.label,
    required this.temp,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 13)),
        Text(
          '${temp.round()}°C',
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _HourlyRow extends StatelessWidget {
  final ForecastItem item;

  const _HourlyRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final hour =
        '${item.dateTime.hour.toString().padLeft(2, '0')}:00';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // Godzina
            SizedBox(
              width: 48,
              child: Text(
                hour,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            // Ikona
            WeatherIcon(iconCode: item.iconCode, size: 36),
            const SizedBox(width: 8),
            // Opis
            Expanded(child: Text(item.description)),
            // Temperatury
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.maxTemperature.round()}°C',
                  style: const TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${item.minTemperature.round()}°C',
                  style: TextStyle(color: Colors.blueGrey.shade400),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}