import '../domain/trip.dart';

abstract final class TripModel {
  /// La API separa viajes y paradas: se juntan en el orden en que ocurrieron.
  static List<TripEvent> listFromJson(Map<String, dynamic> json) => [
    for (final t in json['trips'] as List<dynamic>) _trip(t as Map<String, dynamic>),
    for (final s in json['stops'] as List<dynamic>) _stop(s as Map<String, dynamic>),
  ]..sort((a, b) => a.start.compareTo(b.start));

  static Trip _trip(Map<String, dynamic> json) => Trip(
    start: DateTime.parse(json['start'] as String),
    end: DateTime.parse(json['end'] as String),
    distanceKm: (json['distanceKm'] as num).toDouble(),
    maxSpeedKmh: (json['maxSpeedKmh'] as num).toDouble(),
  );

  static Stop _stop(Map<String, dynamic> json) => Stop(
    start: DateTime.parse(json['start'] as String),
    end: DateTime.parse(json['end'] as String),
  );
}
