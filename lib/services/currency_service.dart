import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'api_exception.dart';

/// Frankfurter: exchange rates between ~30 major currencies. No key needed.
class CurrencyService {
  CurrencyService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Supported currency codes, loaded once and kept in memory.
  Set<String>? _supported;

  Future<Set<String>> supportedCurrencies() async {
    if (_supported != null) return _supported!;
    final json = await _getJson(Uri.https(ApiConfig.frankfurterHost, '/v1/currencies'));
    _supported = json.keys.map((k) => k.toUpperCase()).toSet();
    return _supported!;
  }

  /// How much 1 [from] is worth in [to].
  /// Throws [ApiErrorType.unsupportedCurrency] when Frankfurter doesn't know a
  /// currency (TND, for example) instead of making a request that fails.
  Future<double> fetchRate({required String from, required String to}) async {
    from = from.toUpperCase();
    to = to.toUpperCase();
    if (from == to) return 1.0;

    final supported = await supportedCurrencies();
    for (final code in [from, to]) {
      if (!supported.contains(code)) {
        throw ApiException(ApiErrorType.unsupportedCurrency,
            '$code is not supported by Frankfurter, so conversion is not available.');
      }
    }

    final json = await _getJson(Uri.https(
        ApiConfig.frankfurterHost, '/v1/latest', {'from': from, 'to': to}));
    final rates = json['rates'];
    final rate = rates is Map ? rates[to] : null;
    if (rate is! num) {
      throw ApiException(ApiErrorType.emptyResult, 'No rate found for $from → $to.');
    }
    return rate.toDouble();
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConfig.requestTimeout);
    } on TimeoutException {
      throw const ApiException(ApiErrorType.timeout, 'Currency service timed out.');
    } on http.ClientException {
      throw const ApiException(
          ApiErrorType.noInternet, 'No internet connection for exchange rates.');
    }
    if (response.statusCode != 200) {
      throw ApiException.fromStatus(response.statusCode, 'Frankfurter');
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      return decoded;
    } on FormatException {
      throw const ApiException(
          ApiErrorType.serverDown, 'Frankfurter sent invalid JSON.');
    }
  }
}
