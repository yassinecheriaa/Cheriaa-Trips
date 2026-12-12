import '../config.dart';

/// One country, built from a REST Countries v5 object.
///
/// We only keep the fields we request with `response_fields=`:
/// names.common, codes.alpha_2, flag.url_png, capitals, region, population,
/// currencies, coordinates, area.kilometers
class Country {
  final String code; // ISO alpha-2, e.g. "TN"
  final String name; // names.common
  final String? capital; // capitals[0].name (some countries have none)
  final String region;
  final int population;
  final double? lat;
  final double? lng;
  final String? currencyCode; // currencies[0].code, e.g. "TND"
  final String? currencyName;
  final double? areaKm2; // area.kilometers
  final String flagUrl; // flag.url_png

  const Country({
    required this.code,
    required this.name,
    required this.region,
    required this.population,
    required this.flagUrl,
    this.capital,
    this.lat,
    this.lng,
    this.currencyCode,
    this.currencyName,
    this.areaKm2,
  });

  bool get hasCoordinates => lat != null && lng != null;

  factory Country.fromJson(Map<String, dynamic> json) {
    final code = (_map(json['codes'])?['alpha_2'] as String? ?? '').toUpperCase();

    // capitals: [{ "name": "Tunis", ... }]  (or a plain string, just in case)
    String? capital;
    final capitals = json['capitals'];
    if (capitals is List && capitals.isNotEmpty) {
      final first = capitals.first;
      capital = first is Map ? first['name'] as String? : first?.toString();
    }

    // currencies: [{ "code": "TND", "name": "Tunisian dinar", ... }]
    String? currencyCode;
    String? currencyName;
    final currencies = json['currencies'];
    if (currencies is List && currencies.isNotEmpty && currencies.first is Map) {
      currencyCode = currencies.first['code'] as String?;
      currencyName = currencies.first['name'] as String?;
    }

    final coords = _map(json['coordinates']);
    final flagUrl = _map(json['flag'])?['url_png'] as String?;

    return Country(
      code: code,
      name: _map(json['names'])?['common'] as String? ?? 'Unknown',
      capital: (capital == null || capital.isEmpty) ? null : capital,
      region: (json['region'] as String?)?.trim().isNotEmpty == true
          ? json['region'] as String
          : 'Other',
      population: (json['population'] as num?)?.toInt() ?? 0,
      lat: (coords?['lat'] as num?)?.toDouble(),
      lng: (coords?['lng'] as num?)?.toDouble(),
      currencyCode: currencyCode?.toUpperCase(),
      currencyName: currencyName,
      areaKm2: (_map(json['area'])?['kilometers'] as num?)?.toDouble(),
      flagUrl: (flagUrl == null || flagUrl.isEmpty)
          ? ApiConfig.fallbackFlagUrl(code)
          : flagUrl,
    );
  }

  /// Same shape as the API, so the cached list can be read back with fromJson.
  Map<String, dynamic> toJson() => {
        'names': {'common': name},
        'codes': {'alpha_2': code},
        'flag': {'url_png': flagUrl},
        'capitals': capital == null ? [] : [{'name': capital}],
        'region': region,
        'population': population,
        'currencies': currencyCode == null
            ? []
            : [{'code': currencyCode, 'name': currencyName}],
        'coordinates': {'lat': lat, 'lng': lng},
        'area': {'kilometers': areaKm2},
      };

  static Map<String, dynamic>? _map(dynamic value) =>
      value is Map<String, dynamic> ? value : null;

  @override
  bool operator ==(Object other) => other is Country && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'Country($code, $name)';
}
