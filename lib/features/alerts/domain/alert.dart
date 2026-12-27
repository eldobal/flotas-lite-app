import 'package:equatable/equatable.dart';

enum AlertType { geofenceEnter, geofenceExit, overspeed, noSignal, unknown }

class Alert with Equatable {
  const Alert({
    required this.id,
    required this.type,
    required this.vehicleId,
    required this.message,
    required this.occurredAt,
    required this.createdAt,
    this.acknowledgedAt,
  });

  final int id;
  final AlertType type;
  final int vehicleId;
  final String message;

  /// Cuándo pasó. Con el GPS sin conexión, puede ser mucho antes de [createdAt].
  final DateTime occurredAt;

  /// Cuándo llegó al servidor. Es el orden de la lista.
  final DateTime createdAt;

  /// null mientras nadie la haya reconocido.
  final DateTime? acknowledgedAt;

  bool get isOpen => acknowledgedAt == null;

  /// Si llegó con un atraso que vale la pena contar.
  bool get arrivedLate => createdAt.difference(occurredAt) >= const Duration(minutes: 5);

  @override
  List<Object?> get props => [id, type, vehicleId, message, occurredAt, createdAt, acknowledgedAt];
}
