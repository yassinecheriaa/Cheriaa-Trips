import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/weather.dart';
import 'api_exception.dart';

/// Open-Meteo: current weather from a latitude / longitude. No key needed.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Weather> fetchCurrentWeather(double lat, double lng) async {
    final uri = Uri.https(ApiConfig.openMeteoHost, '/v1/forecast', {
      'latitude': lat.toStringAsFixed(4),
      'longitude': lng.toStringAsFixed(4),
      'current_weather': 'true',
    });

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConfig.requestTimeout);
    } on TimeoutException {
      throw const ApiException(ApiErrorType.timeout, 'Weather service timed out.');
    } on http.ClientException {
      throw const ApiException(
          ApiErrorType.noInternet, 'No internet connection for the weather.');
    }

    if (response.statusCode != 200) {
      throw ApiException.fromStatus(response.statusCode, 'Open-Meteo');
    }

    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final current = json['current_weather'];
      if (current is! Map<String, dynamic>) {
        throw const ApiException(
            ApiErrorType.emptyResult, 'No current weather for this place.');
      }
      return Weather.fromJson(current);
    } on FormatException {
      throw const ApiException(
          ApiErrorType.serverDown, 'Open-Meteo sent invalid JSON.');
    } on TypeError {
      throw const ApiException(
          ApiErrorType.serverDown, 'Open-Meteo sent an unexpected response.');
    }
  }
}
