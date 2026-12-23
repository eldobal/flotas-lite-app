import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

/// Una zona del mapa que genera alertas cuando un vehículo entra o sale.
class Geofence with Equatable {
  const Geofence({
    required this.id,
    required this.name,
    required this.boundary,
    this.holes = const [],
    required this.alertOnEnter,
    required this.alertOnExit,
    required this.active,
  });

  final int id;
  final String name;

  /// Los vértices del borde, sin repetir el primero al final.
  final List<LatLng> boundary;

  /// Zonas interiores que no cuentan. La app no las crea, pero las conserva al editar.
  final List<List<LatLng>> holes;

  final bool alertOnEnter;
  final bool alertOnExit;
  final bool active;

  Geofence copyWith({
    String? name,
    List<LatLng>? boundary,
    bool? alertOnEnter,
    bool? alertOnExit,
    bool? active,
  }) => Geofence(
    id: id,
    name: name ?? this.name,
    boundary: boundary ?? this.boundary,
    holes: holes,
    alertOnEnter: alertOnEnter ?? this.alertOnEnter,
    alertOnExit: alertOnExit ?? this.alertOnExit,
    active: active ?? this.active,
  );

  @override
  List<Object?> get props => [id, name, boundary, holes, alertOnEnter, alertOnExit, active];
}
