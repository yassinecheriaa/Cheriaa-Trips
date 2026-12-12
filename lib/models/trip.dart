/// A trip planned by the user. Stored as JSON in shared_preferences.
///
/// We copy the country name and flag here so My Trips can display the trip
/// even if the country list could not be loaded.
class Trip {
  final String id;
  final String countryCode;
  final String countryName;
  final String flagUrl;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;

  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.flagUrl,
    required this.startDate,
    required this.endDate,
    this.notes = '',
  });

  /// Number of days, first and last day included.
  int get durationDays => endDate.difference(startDate).inDays + 1;

  Trip copyWith({DateTime? startDate, DateTime? endDate, String? notes}) {
    return Trip(
      id: id,
      countryCode: countryCode,
      countryName: countryName,
      flagUrl: flagUrl,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: notes ?? this.notes,
    );
  }

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        countryCode: json['countryCode'] as String,
        countryName: json['countryName'] as String,
        flagUrl: json['flagUrl'] as String? ?? '',
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        notes: json['notes'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryCode': countryCode,
        'countryName': countryName,
        'flagUrl': flagUrl,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'notes': notes,
      };
}
