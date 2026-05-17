import 'package:flutter/material.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/weather_icon.dart';
import '../widgets/detail_tile.dart';
import 'search_city_screen.dart';

class HomeScreen extends StatefulWidget {
  final WeatherViewModel viewModel;

  const HomeScreen({super.key, required this.viewModel});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_refresh);
    Future.microtask(() => widget.viewModel.loadWeather());
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(vm.currentWeather != null
            ? '${vm.currentWeather!.cityName}, ${vm.currentWeather!.country}'
            : 'Pogoda'),
        actions: [
          if (vm.currentWeather != null)
            IconButton(
              icon: Icon(
                vm.isFavourite(vm.city) ? Icons.star : Icons.star_border,
                color: vm.isFavourite(vm.city) ? Colors.amber : null,
              ),
              tooltip: vm.isFavourite(vm.city)
                  ? 'Usuń z ulubionych'
                  : 'Dodaj do ulubionych',
              onPressed: () => vm.toggleFavourite(vm.city),
            ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Zmień miasto',
            onPressed: () async {
              vm.clearError();
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchCityScreen(viewModel: vm),
                ),
              );
              setState(() {});
            },
          ),
        ],
      ),
      body: _buildBody(vm),
    );
  }

  Widget _buildBody(WeatherViewModel vm) {
    if (vm.isLoading && vm.currentWeather == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.currentWeather == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (vm.errorMessage != null) ...[
                const Icon(Icons.error_outline, size: 56, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  vm.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
              ],
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Spróbuj ponownie'),
                onPressed: () => vm.loadWeather(),
              ),
            ],
          ),
        ),
      );
    }

    final weather = vm.currentWeather!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (vm.errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                vm.errorMessage!,
                style: const TextStyle(color: Colors.black87),
              ),
            ),

          // Ikona + temperatura
          Column(
            children: [
              WeatherIcon(iconCode: weather.iconCode, size: 100),
              Text(
                '${weather.temperature.round()}°C',
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(weather.description, style: const TextStyle(fontSize: 20)),
              Text(
                'Min: ${weather.minTemperature.round()}°C  •  Max: ${weather.maxTemperature.round()}°C',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Kafelki szczegółów — 4 wartości z darmowego API
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  DetailTile(
                    icon: Icons.thermostat,
                    label: 'Odczuwalna',
                    value: '${weather.feelsLike.round()}°C',
                    iconColor: Colors.deepOrange,
                  ),
                  DetailTile(
                    icon: Icons.water_drop,
                    label: 'Wilgotność',
                    value: '${weather.humidity}%',
                    iconColor: Colors.blue,
                  ),
                  DetailTile(
                    icon: Icons.air,
                    label: 'Wiatr',
                    value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                    iconColor: Colors.teal,
                  ),
                  DetailTile(
                    icon: Icons.compress,
                    label: 'Ciśnienie',
                    value: '${weather.pressure} hPa',
                    iconColor: Colors.purple,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          if (vm.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
    );
  }
}