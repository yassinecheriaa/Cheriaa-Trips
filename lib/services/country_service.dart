import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/country.dart';
import 'api_exception.dart';

/// All HTTP code for REST Countries v5 lives here (never in a widget).
class CountryService {
  CountryService({http.Client? client, String? apiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey ?? ApiConfig.restCountriesKey;

  final http.Client _client;
  final String _apiKey;

  static const int pageSize = 100; // max allowed by the free plan
  static const int maxPages = 4; // ~250 countries -> 3 pages; 4 is a safety cap

  static const String _fields = 'names.common,codes.alpha_2,flag.url_png,'
      'capitals,region,population,currencies,coordinates,area.kilometers';

  /// Loads every country, page by page (offset 0, 100, 200...).
  Future<List<Country>> fetchAllCountries() async {
    // No key -> don't even call the API: a 401 would count as a failed request
    // against our account (account disabled above 15% of 4xx errors).
    if (_apiKey.isEmpty) {
      throw const ApiException(ApiErrorType.invalidKey,
          'No API key. Run the app with --dart-define=RC_API_KEY=your_key');
    }

    final countries = <Country>[];
    var offset = 0;

    for (var page = 0; page < maxPages; page++) {
      final root = await _getPage(offset);

      final objects = root['objects'];
      if (objects is! List) {
        throw const ApiException(
            ApiErrorType.serverDown, 'REST Countries sent an unexpected response.');
      }

      countries.addAll(objects
          .whereType<Map<String, dynamic>>()
          .map(Country.fromJson)
          .where((c) => c.code.isNotEmpty));

      final meta = root['meta'];
      final hasMore = meta is Map && meta['more'] == true;
      if (!hasMore || objects.isEmpty) break;
      offset += pageSize;
    }

    if (countries.isEmpty) {
      throw const ApiException(
          ApiErrorType.emptyResult, 'REST Countries returned no country.');
    }
    return countries;
  }

  Future<Map<String, dynamic>> _getPage(int offset) async {
    final uri = Uri.parse('${ApiConfig.restCountriesBaseUrl}'
        '?limit=$pageSize&offset=$offset&response_fields=$_fields');

    final http.Response response;
    try {
      response = await _client.get(uri, headers: {
        'Authorization': 'Bearer $_apiKey',
        'Accept': 'application/json',
      }).timeout(ApiConfig.requestTimeout);
    } on TimeoutException {
      throw const ApiException(
          ApiErrorType.timeout, 'REST Countries took too long to answer.');
    } on http.ClientException {
      throw const ApiException(ApiErrorType.noInternet,
          'No internet connection (or the request was blocked).');
    }

    if (response.statusCode != 200) {
      throw ApiException.fromStatus(response.statusCode, 'REST Countries');
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      // The countries are in data.objects; accept a body without "data" too.
      final data = decoded['data'];
      final root = data is Map<String, dynamic> ? data : decoded;
      // An answer can be HTTP 200 but contain an error (like the old v3.1).
      if (root['objects'] == null && decoded['error'] != null) {
        throw ApiException(
            ApiErrorType.badRequest, 'REST Countries: ${decoded['error']}');
      }
      return root;
    } on FormatException {
      throw const ApiException(
          ApiErrorType.serverDown, 'REST Countries sent invalid JSON.');
    }
  }
}
