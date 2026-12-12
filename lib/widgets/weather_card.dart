import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/api_exception.dart';
import '../services/weather_service.dart';

/// Current weather at the country's coordinates (second API, DH-05).
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.country});

  final Country country;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  Future<Weather>? _future;

  @override
  void initState() {
    super.initState();
    _load(); // the request starts ONCE here, never inside build()
  }

  void _load() {
    final c = widget.country;
    if (!c.hasCoordinates) return;
    _future = context.read<WeatherService>().fetchCurrentWeather(c.lat!, c.lng!);
  }

  void _retry() => setState(_load);

  IconData _iconFor(Weather w) {
    final code = w.weatherCode;
    if (code == 0) return w.isDay ? Icons.wb_sunny : Icons.nightlight_round;
    if (code <= 3) return Icons.cloud_queue;
    if (code == 45 || code == 48) return Icons.foggy;
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) return Icons.ac_unit;
    if (code >= 95) return Icons.thunderstorm;
    return Icons.water_drop;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weather now', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (_future == null)
              const Text('No coordinates for this country.')
            else
              FutureBuilder<Weather>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    final error = snapshot.error;
                    final message = error is ApiException
                        ? error.message
                        : 'Could not load the weather.';
                    return Row(
                      children: [
                        Expanded(child: Text(message)),
                        TextButton.icon(
                          onPressed: _retry,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    );
                  }
                  final w = snapshot.data!;
                  return Row(
                    children: [
                      Icon(_iconFor(w), size: 48),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${w.temperature.toStringAsFixed(1)} °C',
                                style: Theme.of(context).textTheme.headlineSmall),
                            Text(w.description),
                            Text('Wind ${w.windSpeed.toStringAsFixed(0)} km/h',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
