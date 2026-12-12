import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/trip.dart';
import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import '../utils/format.dart';
import '../widgets/country_flag.dart';
import 'detail_screen.dart';
import 'trip_form_screen.dart';

/// Favorites + planned trips (PE-01). Both survive a restart (PE-02).
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteCodes = context.watch<FavoritesProvider>().codes.toList()..sort();
    final trips = context.watch<TripsProvider>().trips;
    final countries = context.watch<CountriesProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // ---------------- Favorites ----------------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('Favorites (${favoriteCodes.length})', style: textTheme.titleMedium),
          ),
          if (favoriteCodes.isEmpty)
            const _EmptyHint('Tap ♥ on a country to add it to your favorites.'),
          for (final code in favoriteCodes)
            Builder(builder: (context) {
              // The full Country comes from the loaded list. If the list is
              // not loaded (no internet), we still show the code and its flag.
              final country = countries.countryByCode(code);
              return ListTile(
                leading: _SmallFlag(country?.flagUrl ?? ApiConfig.fallbackFlagUrl(code)),
                title: Text(country?.name ?? code),
                subtitle: Text(country?.capital ?? ''),
                onTap: country == null
                    ? null
                    : () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => DetailScreen(country: country),
                        )),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (country != null)
                      IconButton(
                        tooltip: 'Plan a trip',
                        icon: const Icon(Icons.flight_takeoff),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => TripFormScreen(country: country),
                        )),
                      ),
                    IconButton(
                      tooltip: 'Remove from favorites',
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () => context.read<FavoritesProvider>().toggle(code),
                    ),
                  ],
                ),
              );
            }),
          const Divider(height: 32),

          // ---------------- Trips ----------------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text('Planned trips (${trips.length})', style: textTheme.titleMedium),
          ),
          if (trips.isEmpty)
            const _EmptyHint('Open a country and tap "Plan a trip".'),
          for (final trip in trips) _TripTile(trip: trip),
        ],
      ),
    );
  }
}

class _TripTile extends StatelessWidget {
  const _TripTile({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(trip.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete),
      ),
      onDismissed: (_) {
        final provider = context.read<TripsProvider>();
        provider.removeTrip(trip.id);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Trip to ${trip.countryName} deleted'),
          action: SnackBarAction(label: 'Undo', onPressed: () => provider.addTrip(trip)),
        ));
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: ListTile(
          leading: _SmallFlag(trip.flagUrl),
          title: Text(trip.countryName),
          subtitle: Text(
            '${formatDate(trip.startDate)} → ${formatDate(trip.endDate)}'
            ' · ${trip.durationDays} days'
            '${trip.notes.isEmpty ? '' : '\n${trip.notes}'}',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          isThreeLine: trip.notes.isNotEmpty,
          trailing: const Icon(Icons.edit),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => TripFormScreen(existing: trip),
          )),
        ),
      ),
    );
  }
}

class _SmallFlag extends StatelessWidget {
  const _SmallFlag(this.url);

  final String url;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 32,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: CountryFlag(url: url),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
