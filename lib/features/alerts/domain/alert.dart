import 'package:equatable/equatable.dart';

enum AlertType { geofenceEnter, geofenceExit, overspeed, noSignal, unknown }

class Alert with Equatable {
  const Alert({
    required this.id,
    required this.type,
    required this.vehicleId,
    required this.message,
    required this.createdAt,
    this.acknowledgedAt,
  });

  final int id;
  final AlertType type;
  final int vehicleId;
  final String message;
  final DateTime createdAt;

  /// null mientras nadie la haya reconocido.
  final DateTime? acknowledgedAt;

  bool get isOpen => acknowledgedAt == null;

  @override
  List<Object?> get props => [id, type, vehicleId, message, createdAt, acknowledgedAt];
}
