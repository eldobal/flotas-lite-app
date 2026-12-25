import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class VehiclePosition with Equatable {
  const VehiclePosition({
    required this.point,
    required this.recordedAt,
    this.speedKmh,
    this.heading,
  });

  final LatLng point;
  final DateTime recordedAt;
  final double? speedKmh;

  /// Rumbo en grados desde el norte, en sentido horario.
  final double? heading;

  @override
  List<Object?> get props => [point, recordedAt, speedKmh, heading];
}

class Vehicle with Equatable {
  const Vehicle({
    required this.id,
    required this.plate,
    required this.name,
    required this.speedLimitKmh,
    required this.active,
    this.lastPosition,
  });

  final int id;
  final String plate;
  final String name;
  final double speedLimitKmh;
  final bool active;

  /// null si el vehículo nunca ha enviado una posición.
  final VehiclePosition? lastPosition;

  bool get isSpeeding => (lastPosition?.speedKmh ?? 0) > speedLimitKmh;

  /// El mapa muestra los activos que han informado alguna posición.
  bool get isOnMap => active && lastPosition != null;

  /// Cuánto puede pasar sin una posición antes de darlo por sin señal.
  static const signalTimeout = Duration(minutes: 5);

  /// Cuánto lleva sin señal en [now], o null si la tiene. Sin posiciones o desactivado no cuenta.
  Duration? silenceAt(DateTime now) {
    final position = lastPosition;
    if (!active || position == null) return null;
    final silence = now.difference(position.recordedAt);
    return silence > signalTimeout ? silence : null;
  }

  Vehicle copyWith({
    String? plate,
    String? name,
    double? speedLimitKmh,
    bool? active,
    VehiclePosition? lastPosition,
  }) => Vehicle(
    id: id,
    plate: plate ?? this.plate,
    name: name ?? this.name,
    speedLimitKmh: speedLimitKmh ?? this.speedLimitKmh,
    active: active ?? this.active,
    lastPosition: lastPosition ?? this.lastPosition,
  );

  /// Avanza a [position], salvo que sea anterior a la que ya tiene.
  Vehicle movedTo(VehiclePosition? position) {
    if (position == null) return this;
    final current = lastPosition;
    if (current != null && position.recordedAt.isBefore(current.recordedAt)) return this;
    return copyWith(lastPosition: position);
  }

  @override
  List<Object?> get props => [id, plate, name, speedLimitKmh, active, lastPosition];
}
