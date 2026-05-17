import 'package:flutter/material.dart';
import '../viewmodels/weather_view_model.dart';

/// Ekran ulubionych miast.
/// Tap na miasto ładuje dla niego pogodę i przełącza na zakładkę Pogoda.
class FavouritesScreen extends StatefulWidget {
  final WeatherViewModel viewModel;
  /// Callback do przełączenia TabBar na zakładkę Pogoda (index 0)
  final VoidCallback onCitySelected;

  const FavouritesScreen({
    super.key,
    required this.viewModel,
    required this.onCitySelected,
  });

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_refresh);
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
    final favourites = widget.viewModel.favourites;

    if (favourites.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_border, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Brak ulubionych miast',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              'Dodaj miasto klikając ★ na ekranie pogody.',
              style: TextStyle(color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: favourites.length,
      itemBuilder: (context, index) {
        final city = favourites[index];
        final isCurrent = city.toLowerCase() ==
            widget.viewModel.city.toLowerCase();

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            leading: Icon(
              Icons.location_city,
              color: isCurrent
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
            ),
            title: Text(
              city,
              style: TextStyle(
                fontWeight:
                    isCurrent ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            subtitle: isCurrent ? const Text('Aktualnie wybrane') : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Załaduj pogodę dla miasta
                IconButton(
                  icon: const Icon(Icons.cloud_download_outlined),
                  tooltip: 'Pokaż pogodę',
                  onPressed: () async {
                    await widget.viewModel.loadWeatherForCity(city);
                    widget.onCitySelected();
                  },
                ),
                // Usuń z ulubionych
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: 'Usuń z ulubionych',
                  onPressed: () {
                    widget.viewModel.removeFavourite(city);
                  },
                ),
              ],
            ),
            onTap: () async {
              await widget.viewModel.loadWeatherForCity(city);
              widget.onCitySelected();
            },
          ),
        );
      },
    );
  }
}