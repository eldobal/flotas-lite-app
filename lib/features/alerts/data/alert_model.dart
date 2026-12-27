import '../domain/alert.dart';

abstract final class AlertModel {
  static Alert fromJson(Map<String, dynamic> json) => Alert(
    id: json['id'] as int,
    type: switch (json['type']) {
      'GEOFENCE_ENTER' => AlertType.geofenceEnter,
      'GEOFENCE_EXIT' => AlertType.geofenceExit,
      'OVERSPEED' => AlertType.overspeed,
      'NO_SIGNAL' => AlertType.noSignal,
      // Un tipo nuevo del backend no debe romper la lista: su mensaje igual se entiende.
      _ => AlertType.unknown,
    },
    vehicleId: json['vehicleId'] as int,
    message: json['message'] as String,
    // Un servidor anterior no la envía.
    occurredAt: DateTime.parse((json['occurredAt'] ?? json['createdAt']) as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    acknowledgedAt: switch (json['acknowledgedAt']) {
      final String date => DateTime.parse(date),
      _ => null,
    },
  );
}
