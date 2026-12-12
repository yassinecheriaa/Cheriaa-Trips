import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/countries_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/trips_provider.dart';
import 'screens/home_screen.dart';
import 'services/country_service.dart';
import 'services/currency_service.dart';
import 'services/storage_service.dart';
import 'services/weather_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TravelExplorerApp());
}

class TravelExplorerApp extends StatelessWidget {
  const TravelExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // All providers are registered here, at the top of the tree (SM-02),
    // so every screen (Explore, Detail, My Trips) reads the same instances.
    return MultiProvider(
      providers: [
        // 1. Services: plain objects, one instance each for the whole app.
        Provider<CountryService>(create: (_) => CountryService()),
        Provider<WeatherService>(create: (_) => WeatherService()),
        Provider<CurrencyService>(create: (_) => CurrencyService()),
        Provider<StorageService>(create: (_) => StorageService()),

        // 2. State: ChangeNotifiers that rebuild the UI when they change.
        // `create` runs only once, so the list is loaded once — not in build().
        ChangeNotifierProvider<CountriesProvider>(
          create: (ctx) => CountriesProvider(
            service: ctx.read<CountryService>(),
            storage: ctx.read<StorageService>(),
          )..loadCountries(),
        ),
        ChangeNotifierProvider<FavoritesProvider>(
          create: (ctx) => FavoritesProvider(ctx.read<StorageService>())..load(),
        ),
        ChangeNotifierProvider<TripsProvider>(
          create: (ctx) => TripsProvider(ctx.read<StorageService>())..load(),
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (ctx) => ThemeProvider(ctx.read<StorageService>())..load(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) => MaterialApp(
          title: 'Cheriaa Trips',
          debugShowCheckedModeBanner: false,
          themeMode: theme.mode,
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          home: const HomeScreen(),
        ),
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF0E7C86), // teal "travel" color
      brightness: brightness,
    );
  }
}
