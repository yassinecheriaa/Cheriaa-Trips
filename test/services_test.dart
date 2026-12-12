import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_explorer/services/api_exception.dart';
import 'package:travel_explorer/services/country_service.dart';
import 'package:travel_explorer/services/currency_service.dart';

/// These tests never touch the real APIs (and never use our quota):
/// MockClient answers instead of the network.
void main() {
  Map<String, dynamic> country(String code, String name) => {
        'names': {'common': name},
        'codes': {'alpha_2': code},
        'region': 'Europe',
        'population': 1,
      };

  group('CountryService', () {
    test('loads every page while meta.more is true', () async {
      final offsets = <String>[];
      final client = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer test-key');
        final offset = request.url.queryParameters['offset']!;
        offsets.add(offset);
        final body = offset == '0'
            ? {
                'data': {
                  'objects': [country('FR', 'France'), country('DE', 'Germany')],
                  'meta': {'more': true},
                }
              }
            : {
                'data': {
                  'objects': [country('IT', 'Italy')],
                  'meta': {'more': false},
                }
              };
        return http.Response(jsonEncode(body), 200);
      });

      final service = CountryService(client: client, apiKey: 'test-key');
      final result = await service.fetchAllCountries();

      expect(result.map((c) => c.code), ['FR', 'DE', 'IT']);
      expect(offsets, ['0', '100']);
    });

    test('401 becomes an invalidKey ApiException', () async {
      final client = MockClient((_) async => http.Response('Unauthorized', 401));
      final service = CountryService(client: client, apiKey: 'bad');
      expect(
        service.fetchAllCountries(),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.invalidKey)),
      );
    });

    test('no key: throws WITHOUT calling the API', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      });
      final service = CountryService(client: client, apiKey: '');
      await expectLater(service.fetchAllCountries(), throwsA(isA<ApiException>()));
      expect(calls, 0);
    });

    test('network failure becomes noInternet', () async {
      final client = MockClient((_) async => throw http.ClientException('offline'));
      final service = CountryService(client: client, apiKey: 'k');
      expect(
        service.fetchAllCountries(),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.noInternet)),
      );
    });
  });

  group('CurrencyService', () {
    final client = MockClient((request) async {
      if (request.url.path == '/v1/currencies') {
        return http.Response(jsonEncode({'EUR': 'Euro', 'USD': 'US Dollar'}), 200);
      }
      return http.Response(
          jsonEncode({'amount': 1, 'base': 'EUR', 'rates': {'USD': 1.08}}), 200);
    });

    test('returns the rate for supported currencies', () async {
      final rate = await CurrencyService(client: client).fetchRate(from: 'EUR', to: 'USD');
      expect(rate, 1.08);
    });

    test('TND is not supported: clear error, no crash', () async {
      expect(
        CurrencyService(client: client).fetchRate(from: 'EUR', to: 'TND'),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.unsupportedCurrency)),
      );
    });

    test('same currency: rate 1 without any request', () async {
      expect(await CurrencyService(client: client).fetchRate(from: 'EUR', to: 'EUR'), 1.0);
    });
  });
}
