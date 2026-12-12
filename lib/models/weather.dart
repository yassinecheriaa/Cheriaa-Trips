/// Current weather from Open-Meteo (`current_weather=true`).
class Weather {
  final double temperature; // °C
  final double windSpeed; // km/h
  final int weatherCode; // WMO code
  final bool isDay;

  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.isDay,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0,
      windSpeed: (json['windspeed'] as num?)?.toDouble() ?? 0,
      weatherCode: (json['weathercode'] as num?)?.toInt() ?? -1,
      isDay: (json['is_day'] as num?)?.toInt() == 1,
    );
  }

  /// Human readable label for the WMO weather code.
  String get description {
    final c = weatherCode;
    if (c == 0) return 'Clear sky';
    if (c == 1) return 'Mainly clear';
    if (c == 2) return 'Partly cloudy';
    if (c == 3) return 'Overcast';
    if (c == 45 || c == 48) return 'Fog';
    if (c >= 51 && c <= 57) return 'Drizzle';
    if (c >= 61 && c <= 67) return 'Rain';
    if (c >= 71 && c <= 77) return 'Snow';
    if (c >= 80 && c <= 82) return 'Rain showers';
    if (c == 85 || c == 86) return 'Snow showers';
    if (c >= 95) return 'Thunderstorm';
    return 'Unknown';
  }
}
