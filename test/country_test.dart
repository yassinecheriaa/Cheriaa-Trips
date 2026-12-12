import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/models/trip.dart';
import 'package:travel_explorer/utils/format.dart';

void main() {
  // Shape of one object in data.objects (REST Countries v5).
  final tunisiaJson = <String, dynamic>{
    'names': {'common': 'Tunisia'},
    'codes': {'alpha_2': 'TN'},
    'flag': {'url_png': 'https://flags.restcountries.com/v5/w320/tn.png'},
    'capitals': [
      {'name': 'Tunis'}
    ],
    'region': 'Africa',
    'population': 11818618,
    'currencies': [
      {'code': 'TND', 'name': 'Tunisian dinar'}
    ],
    'coordinates': {'lat': 34.0, 'lng': 9.0},
    'area': {'kilometers': 163610},
  };

  group('Country.fromJson', () {
    test('reads every field we use', () {
      final c = Country.fromJson(tunisiaJson);
      expect(c.code, 'TN');
      expect(c.name, 'Tunisia');
      expect(c.capital, 'Tunis');
      expect(c.region, 'Africa');
      expect(c.population, 11818618);
      expect(c.currencyCode, 'TND');
      expect(c.lat, 34.0);
      expect(c.lng, 9.0);
      expect(c.areaKm2, 163610);
      expect(c.hasCoordinates, isTrue);
    });

    test('does not crash when optional fields are missing', () {
      final c = Country.fromJson({
        'names': {'common': 'Antarctica'},
        'codes': {'alpha_2': 'AQ'},
        'capitals': [],
        'population': 0,
      });
      expect(c.capital, isNull);
      expect(c.currencyCode, isNull);
      expect(c.hasCoordinates, isFalse);
      expect(c.region, 'Other');
      // no flag in the JSON -> fallback URL built from the code
      expect(c.flagUrl, contains('/aq.png'));
    });

    test('toJson then fromJson gives the same country (used by the cache)', () {
      final original = Country.fromJson(tunisiaJson);
      final copy = Country.fromJson(original.toJson());
      expect(copy.name, original.name);
      expect(copy.capital, original.capital);
      expect(copy.currencyCode, original.currencyCode);
      expect(copy.lat, original.lat);
      expect(copy.population, original.population);
    });
  });

  group('Trip', () {
    test('durationDays counts the first and the last day', () {
      final trip = Trip(
        id: '1',
        countryCode: 'TN',
        countryName: 'Tunisia',
        flagUrl: '',
        startDate: DateTime(2027, 7, 1),
        endDate: DateTime(2027, 7, 10),
      );
      expect(trip.durationDays, 10);
      expect(Trip.fromJson(trip.toJson()).endDate, trip.endDate);
    });
  });

  test('formatNumber adds thousands separators', () {
    expect(formatNumber(11818618), '11,818,618');
    expect(formatNumber(999), '999');
    expect(formatNumber(1000), '1,000');
  });
}
