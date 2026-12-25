import 'package:latlong2/latlong.dart';

import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';

/// Traduce entre el JSON de la API y las entidades.
abstract final class VehicleModel {
  static Vehicle fromJson(Map<String, dynamic> json) => Vehicle(
    id: json['id'] as int,
    plate: json['plate'] as String,
    name: json['name'] as String,
    speedLimitKmh: (json['speedLimitKmh'] as num).toDouble(),
    active: json['active'] as bool,
    lastPosition: switch (json['lastPosition']) {
      final Map<String, dynamic> position => positionFromJson(position),
      _ => null,
    },
  );

  static VehicleWithKey withKeyFromJson(Map<String, dynamic> json) => (
    vehicle: fromJson(json['vehicle'] as Map<String, dynamic>),
    deviceKey: json['deviceKey'] as String,
  );

  /// Sirve para la última posición, el historial y los mensajes en vivo: comparten los mismos campos.
  static VehiclePosition positionFromJson(Map<String, dynamic> json) => VehiclePosition(
    point: LatLng((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble()),
    recordedAt: DateTime.parse(json['recordedAt'] as String),
    speedKmh: (json['speedKmh'] as num?)?.toDouble(),
    heading: (json['heading'] as num?)?.toDouble(),
  );

  static LivePosition liveFromJson(Map<String, dynamic> json) =>
      (vehicleId: json['vehicleId'] as int, position: positionFromJson(json));

  static Map<String, dynamic> toUpdateJson(Vehicle v) => {
    'plate': v.plate,
    'name': v.name,
    'speedLimitKmh': v.speedLimitKmh,
    'active': v.active,
  };
}
