import 'package:flutter/material.dart';

/// Reużywalny widget ikony pogodowej z OpenWeather CDN.
/// Wyświetla fallback jeśli nie uda się załadować obrazka.
class WeatherIcon extends StatelessWidget {
  final String iconCode;
  final double size;

  const WeatherIcon({
    super.key,
    required this.iconCode,
    this.size = 50,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      'https://openweathermap.org/img/wn/$iconCode@2x.png',
      width: size,
      height: size,
      errorBuilder: (_, __, ___) =>
          Icon(Icons.cloud, size: size * 0.8, color: Colors.blueGrey),
    );
  }
}