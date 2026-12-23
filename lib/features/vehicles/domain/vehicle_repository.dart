import 'vehicle.dart';

/// Un vehículo recién creado. [deviceKey] es la clave de su GPS y el servidor la entrega solo esta vez.
typedef CreatedVehicle = ({Vehicle vehicle, String deviceKey});

typedef LivePosition = ({int vehicleId, VehiclePosition position});

abstract interface class VehicleRepository {
  Future<List<Vehicle>> list();
  Future<CreatedVehicle> create({
    required String plate,
    required String name,
    required double speedLimitKmh,
  });
  Future<Vehicle> update(Vehicle vehicle);
  Future<void> deactivate(int id);

  /// Las últimas posiciones, de la más reciente a la más antigua.
  Future<List<VehiclePosition>> history(int id);

  Stream<LivePosition> get livePositions;

  /// Avisa al recuperar el tiempo real: pudo haber cambios que no llegaron.
  Stream<void> get onReconnected;
}
