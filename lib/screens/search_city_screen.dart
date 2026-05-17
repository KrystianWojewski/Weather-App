import 'package:flutter/material.dart';
import '../viewmodels/weather_view_model.dart';

class SearchCityScreen extends StatefulWidget {
  final WeatherViewModel viewModel;

  const SearchCityScreen({super.key, required this.viewModel});

  @override
  State<SearchCityScreen> createState() => _SearchCityScreenState();
}

class _SearchCityScreenState extends State<SearchCityScreen> {
  final TextEditingController _controller = TextEditingController();
  String? localError;
  bool isSubmitting = false;

  Future<void> _submit() async {
    final city = _controller.text.trim();

    if (city.isEmpty) {
      setState(() => localError = 'Wpisz nazwę miasta');
      return;
    }

    setState(() {
      localError = null;
      isSubmitting = true;
    });

    widget.viewModel.setCity(city);
    final success = await widget.viewModel.loadWeather();

    if (!mounted) return;

    setState(() => isSubmitting = false);

    if (success) {
      Navigator.pop(context);
    } else {
      setState(() {
        localError = widget.viewModel.errorMessage ?? 'Wystąpił błąd';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zmiana miasta')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Wpisz nazwę miasta',
                border: const OutlineInputBorder(),
                errorText: localError,
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isSubmitting ? null : _submit,
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Pobierz pogodę'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Wróć'),
            ),
          ],
        ),
      ),
    );
  }
}