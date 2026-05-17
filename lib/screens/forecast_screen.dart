import 'package:flutter/material.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/weather_icon.dart';
import 'forecast_detail_screen.dart';

class ForecastScreen extends StatelessWidget {
  final WeatherViewModel viewModel;

  const ForecastScreen({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final forecast = viewModel.forecast;

    if (forecast.isEmpty) {
      return const Center(child: Text('Brak danych prognozy.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: forecast.length,
      itemBuilder: (context, index) {
        final item = forecast[index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            leading: WeatherIcon(iconCode: item.iconCode, size: 50),
            title: Text(
              _formatDate(item.date),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(item.description),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.maxTemperature.round()}°C',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${item.minTemperature.round()}°C',
                  style: TextStyle(color: Colors.blueGrey.shade400),
                ),
              ],
            ),
            // Tap otwiera widok szczegółowy dnia
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ForecastDetailScreen(day: item),
                ),
              );
            },
          ),
        );
      },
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
        'sty', 'lut', 'mar', 'kwi', 'maj', 'cze',
        'lip', 'sie', 'wrz', 'paź', 'lis', 'gru',
      ];
      final weekday = weekdays[date.weekday - 1];
      final month = months[date.month - 1];
      return '$weekday, ${date.day} $month';
    } catch (_) {
      return dateStr;
    }
  }
}