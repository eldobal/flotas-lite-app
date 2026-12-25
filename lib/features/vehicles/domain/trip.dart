import 'package:equatable/equatable.dart';

/// Lo que hizo un vehículo durante un rato: un viaje o una parada. Los separa el servidor.
sealed class TripEvent with Equatable {
  const TripEvent({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

class Trip extends TripEvent {
  const Trip({
    required super.start,
    required super.end,
    required this.distanceKm,
    required this.maxSpeedKmh,
  });

  final double distanceKm;
  final double maxSpeedKmh;

  @override
  List<Object?> get props => [start, end, distanceKm, maxSpeedKmh];
}

class Stop extends TripEvent {
  const Stop({required super.start, required super.end});

  @override
  List<Object?> get props => [start, end];
}
