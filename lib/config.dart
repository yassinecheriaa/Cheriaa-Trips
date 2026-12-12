/// Central place for API URLs and the API key.
///
/// The REST Countries key is NEVER written in the code. It is injected at
/// build time with:
///   flutter run --dart-define=RC_API_KEY=your_key
class ApiConfig {
  ApiConfig._();

  /// Empty string when the app was started without --dart-define.
  static const String restCountriesKey = String.fromEnvironment('RC_API_KEY');

  static const String restCountriesBaseUrl =
      'https://api.restcountries.com/countries/v5';

  /// Flags are also served without a key (used as a fallback).
  static String fallbackFlagUrl(String alpha2) =>
      'https://flags.restcountries.com/v5/w320/${alpha2.toLowerCase()}.png';

  static const String openMeteoHost = 'api.open-meteo.com';
  static const String frankfurterHost = 'api.frankfurter.dev';

  static const Duration requestTimeout = Duration(seconds: 15);
}
