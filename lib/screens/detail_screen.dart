import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../utils/format.dart';
import '../widgets/country_flag.dart';
import '../widgets/currency_converter.dart';
import '../widgets/weather_card.dart';
import 'trip_form_screen.dart';

/// Country info + the two chained APIs (weather and currency) (NV-02).
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(country.code);

    return Scaffold(
      // The AppBar shows a back arrow automatically (NV-01).
      appBar: AppBar(
        title: Text(country.name),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null),
            // Same provider as Explore & My Trips -> instant update (SM-03).
            onPressed: () => context.read<FavoritesProvider>().toggle(country.code),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.flight_takeoff),
        label: const Text('Plan a trip'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => TripFormScreen(country: country),
        )),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 3 / 2,
              child: Hero(
                tag: 'flag-${country.code}',
                child: CountryFlag(url: country.flagUrl, fit: BoxFit.contain),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _InfoTile(Icons.location_city, 'Capital', country.capital ?? '—'),
                _InfoTile(Icons.public, 'Region', country.region),
                _InfoTile(Icons.people, 'Population', formatNumber(country.population)),
                _InfoTile(Icons.square_foot, 'Area',
                    country.areaKm2 == null ? '—' : '${formatNumber(country.areaKm2!)} km²'),
                _InfoTile(
                  Icons.payments,
                  'Currency',
                  country.currencyCode == null
                      ? '—'
                      : '${country.currencyName ?? ''} (${country.currencyCode})'.trim(),
                ),
                if (country.hasCoordinates)
                  _InfoTile(Icons.my_location, 'Coordinates',
                      '${country.lat!.toStringAsFixed(2)}, ${country.lng!.toStringAsFixed(2)}'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          WeatherCard(country: country),
          const SizedBox(height: 8),
          CurrencyConverter(country: country),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(label),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: Text(value, textAlign: TextAlign.end),
      ),
    );
  }
}
