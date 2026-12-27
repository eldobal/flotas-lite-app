import 'dart:async';

import 'package:flotas_lite_app/core/network/api_exception.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert_repository.dart';
import 'package:flotas_lite_app/features/geofences/domain/geofence.dart';
import 'package:flotas_lite_app/features/geofences/domain/geofence_repository.dart';
import 'package:flotas_lite_app/features/users/domain/app_user.dart';
import 'package:flotas_lite_app/features/users/domain/user_repository.dart';
import 'package:flotas_lite_app/features/vehicles/domain/trip.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle_repository.dart';
import 'package:latlong2/latlong.dart';

const noConnection = ApiException('No se pudo conectar con el servidor. Revisa tu conexión.');

final noon = DateTime.utc(2026, 12, 23, 12);

VehiclePosition positionAt(int minute, {double lat = -33.4}) => VehiclePosition(
  point: LatLng(lat, -70.6),
  recordedAt: noon.add(Duration(minutes: minute)),
  speedKmh: 50,
  heading: 90,
);

Vehicle vehicle(int id, String plate, {VehiclePosition? position}) => Vehicle(
  id: id,
  plate: plate,
  name: 'Camión $id',
  speedLimitKmh: 80,
  active: true,
  lastPosition: position,
);

Alert alert(
  int id, {
  bool open = true,
  AlertType type = AlertType.overspeed,
  Duration delay = Duration.zero,
}) => Alert(
  id: id,
  type: type,
  vehicleId: 1,
  message: 'Alerta $id',
  occurredAt: noon.subtract(delay),
  createdAt: noon,
  acknowledgedAt: open ? null : noon,
);

class FakeVehicles implements VehicleRepository {
  final live = StreamController<LivePosition>.broadcast(sync: true);
  final reconnected = StreamController<void>.broadcast(sync: true);
  Future<List<Vehicle>> Function() onList = () async => [];
  Future<List<VehiclePosition>> Function() onHistory = () async => [];
  Future<List<TripEvent>> Function(DateTime from, DateTime to) onTrips = (_, _) async => [];
  Future<List<VehiclePosition>> Function() onRoute = () async => [];
  Completer<void>? holdCreate;
  ApiException? failure;

  @override
  Future<List<Vehicle>> list() => onList();
  @override
  Future<VehicleWithKey> create({
    required String plate,
    required String name,
    required double speedLimitKmh,
  }) async {
    await holdCreate?.future;
    if (failure case final f?) throw f;
    return (vehicle: vehicle(99, plate.toUpperCase()), deviceKey: 'clave-gps');
  }

  @override
  Future<Vehicle> update(Vehicle v) async => failure == null ? v : throw failure!;
  @override
  Future<void> deactivate(int id) async => failure == null ? null : throw failure!;
  Future<VehicleWithKey> Function(int id) onRegenerateKey = (id) async =>
      (vehicle: vehicle(id, 'AAAA11'), deviceKey: 'clave-nueva');

  @override
  Future<VehicleWithKey> regenerateKey(int id) => onRegenerateKey(id);
  @override
  Future<List<VehiclePosition>> history(int id) => onHistory();
  @override
  Future<List<TripEvent>> trips(int id, {required DateTime from, required DateTime to}) =>
      onTrips(from, to);
  @override
  Future<List<VehiclePosition>> route(int id, {required DateTime from, required DateTime to}) =>
      onRoute();
  @override
  Stream<LivePosition> get livePositions => live.stream;
  @override
  Stream<void> get onReconnected => reconnected.stream;
}

class FakeAlerts implements AlertRepository {
  final live = StreamController<Alert>.broadcast(sync: true);
  Future<List<Alert>> Function(bool onlyOpen) onList = (_) async => [];
  ApiException? failure;

  @override
  Future<List<Alert>> list({required bool onlyOpen}) => onList(onlyOpen);
  @override
  Future<Alert> acknowledge(int id) async {
    await holdAcknowledge?.future;
    return failure == null ? alert(id, open: false) : throw failure!;
  }

  /// Lo que recibió el servidor en cada llamada a [acknowledgeAll].
  final acknowledged = <List<int>>[];
  Completer<void>? holdAcknowledge;

  @override
  Future<List<Alert>> acknowledgeAll(List<int> ids) async {
    await holdAcknowledge?.future;
    if (failure case final f?) throw f;
    acknowledged.add(ids);
    // El servidor no garantiza el orden.
    return [for (final id in ids.reversed) alert(id, open: false)];
  }

  @override
  Stream<Alert> get liveAlerts => live.stream;
  @override
  Stream<void> get onReconnected => const Stream.empty();
}

/// Guarda como el servidor: cada [create] agrega una, aunque se repita.
class FakeGeofences implements GeofenceRepository {
  final reconnected = StreamController<void>.broadcast(sync: true);
  List<Geofence> items = [];

  /// Cuántas veces se pidió la lista.
  int listed = 0;

  /// Falla toda petición, sin llegar al servidor.
  ApiException? failure;

  /// El servidor crea la geocerca, pero su respuesta no llega.
  bool loseResponse = false;
  Completer<void>? holdCreate;

  @override
  Future<List<Geofence>> list() async {
    listed++;
    return failure == null ? [...items] : throw failure!;
  }

  @override
  Future<Geofence> create({
    required String name,
    required List<LatLng> boundary,
    required bool alertOnEnter,
    required bool alertOnExit,
  }) async {
    await holdCreate?.future;
    if (failure case final f?) throw f;
    final created = Geofence(
      id: 99 + items.length,
      name: name,
      boundary: boundary,
      alertOnEnter: alertOnEnter,
      alertOnExit: alertOnExit,
      active: true,
    );
    items = [...items, created];
    if (loseResponse) throw noConnection;
    return created;
  }

  @override
  Future<Geofence> update(Geofence g) async {
    if (failure case final f?) throw f;
    items = [for (final i in items) i.id == g.id ? g : i];
    return g;
  }

  @override
  Future<void> deactivate(int id) async {
    if (failure case final f?) throw f;
    items = [for (final i in items) i.id == id ? i.copyWith(active: false) : i];
  }

  @override
  Stream<void> get onReconnected => reconnected.stream;
}

AppUser driver(int id, String name, {int? vehicleId, bool active = true}) => AppUser(
  id: id,
  email: 'persona$id@ejemplo.cl',
  name: name,
  isAdmin: false,
  vehicleId: vehicleId,
  active: active,
);

class FakeUsers implements UserRepository {
  List<AppUser> items = [];

  /// Falla toda petición, sin llegar al servidor.
  ApiException? failure;

  /// Las claves que recibió el servidor, por usuario.
  final passwords = <int, String>{};

  @override
  Future<List<AppUser>> list() async => failure == null ? [...items] : throw failure!;

  @override
  Future<AppUser> create({
    required String email,
    required String name,
    required String password,
    required bool isAdmin,
    required int? vehicleId,
  }) async {
    if (failure case final f?) throw f;
    final created = AppUser(
      id: 90 + items.length,
      email: email,
      name: name,
      isAdmin: isAdmin,
      vehicleId: vehicleId,
      active: true,
    );
    items = [...items, created];
    passwords[created.id] = password;
    return created;
  }

  @override
  Future<AppUser> update(AppUser user) async {
    if (failure case final f?) throw f;
    items = [for (final u in items) u.id == user.id ? user : u];
    return user;
  }

  @override
  Future<void> resetPassword(int id, String password) async {
    if (failure case final f?) throw f;
    passwords[id] = password;
  }
}
