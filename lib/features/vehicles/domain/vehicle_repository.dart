import 'trip.dart';
import 'vehicle.dart';

/// Un vehículo con la clave recién generada de su GPS. El servidor entrega cada clave una sola vez.
typedef VehicleWithKey = ({Vehicle vehicle, String deviceKey});

typedef LivePosition = ({int vehicleId, VehiclePosition position});

/// Cuántas posiciones tiene el historial como máximo. Es también el máximo de la API por petición.
const historyLimit = 500;

abstract interface class VehicleRepository {
  Future<List<Vehicle>> list();
  Future<VehicleWithKey> create({
    required String plate,
    required String name,
    required double speedLimitKmh,
  });
  Future<Vehicle> update(Vehicle vehicle);
  Future<void> deactivate(int id);

  /// Reemplaza la clave del GPS: la anterior deja de funcionar al instante.
  Future<VehicleWithKey> regenerateKey(int id);

  /// Las últimas [historyLimit] posiciones, de la más reciente a la más antigua.
  Future<List<VehiclePosition>> history(int id);

  /// Viajes y paradas entre [from] y [to], ambos incluidos, del más temprano al más tardío.
  Future<List<TripEvent>> trips(int id, {required DateTime from, required DateTime to});

  /// Las posiciones de un viaje, de la más reciente a la más antigua. Si son más de 5.000, solo esas.
  Future<List<VehiclePosition>> route(int id, {required DateTime from, required DateTime to});

  Stream<LivePosition> get livePositions;

  /// Avisa al recuperar el tiempo real: pudo haber cambios que no llegaron.
  Stream<void> get onReconnected;
}
