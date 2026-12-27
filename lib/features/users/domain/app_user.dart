import 'package:equatable/equatable.dart';

/// Una cuenta para entrar a la app: administrador o conductor.
class AppUser with Equatable {
  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.isAdmin,
    required this.vehicleId,
    required this.active,
  });

  final int id;
  final String email;
  final String name;
  final bool isAdmin;

  /// null en un administrador y en un conductor sin vehículo.
  final int? vehicleId;
  final bool active;

  AppUser withActive(bool active) => AppUser(
    id: id,
    email: email,
    name: name,
    isAdmin: isAdmin,
    vehicleId: vehicleId,
    active: active,
  );

  @override
  List<Object?> get props => [id, email, name, isAdmin, vehicleId, active];
}
