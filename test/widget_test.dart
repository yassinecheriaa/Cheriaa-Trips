import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/providers/favorites_provider.dart';
import 'package:travel_explorer/services/storage_service.dart';
import 'package:travel_explorer/widgets/country_card.dart';

void main() {
  testWidgets('CountryCard shows name + capital and toggles the favorite',
      (tester) async {
    SharedPreferences.setMockInitialValues({}); // fake storage for tests
    final favorites = FavoritesProvider(StorageService());

    const country = Country(
      code: 'TN',
      name: 'Tunisia',
      capital: 'Tunis',
      region: 'Africa',
      population: 11818618,
      flagUrl: 'https://flags.restcountries.com/v5/w320/tn.png',
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: favorites,
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 220,
              child: CountryCard(country: country, onTap: () {}),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Tunisia'), findsOneWidget);
    expect(find.text('Tunis'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();

    expect(favorites.isFavorite('TN'), isTrue);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
}
