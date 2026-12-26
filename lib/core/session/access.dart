import 'package:equatable/equatable.dart';

/// El rol y el vehículo de quien usa la app. Decide qué se muestra; el permiso lo decide el servidor.
class Access with Equatable {
  const Access.admin() : isAdmin = true, vehicleId = null;
  const Access.driver(this.vehicleId) : isAdmin = false;

  /// Sin rol es administrador: así quedaron las cuentas de antes de que hubiera roles.
  /// Un rol desconocido recibe el trato con menos permisos.
  factory Access.fromJson(Map<String, dynamic> json) => switch (json['role']) {
    null || 'ADMIN' => const Access.admin(),
    _ => Access.driver((json['vehicleId'] as num?)?.toInt()),
  };

  final bool isAdmin;

  /// El vehículo del conductor, o null si aún no tiene.
  final int? vehicleId;

  bool get lacksVehicle => !isAdmin && vehicleId == null;

  Map<String, dynamic> toJson() => {'role': isAdmin ? 'ADMIN' : 'DRIVER', 'vehicleId': vehicleId};

  @override
  List<Object?> get props => [isAdmin, vehicleId];
}
