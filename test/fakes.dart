import 'dart:async';

import 'package:flotas_lite_app/core/network/api_exception.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert_repository.dart';
import 'package:flotas_lite_app/features/geofences/domain/geofence.dart';
import 'package:flotas_lite_app/features/geofences/domain/geofence_repository.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle_repository.dart';
import 'package:latlong2/latlong.dart';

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

Alert alert(int id, {bool open = true}) => Alert(
  id: id,
  type: AlertType.overspeed,
  vehicleId: 1,
  message: 'Alerta $id',
  createdAt: noon,
  acknowledgedAt: open ? null : noon,
);

class FakeVehicles implements VehicleRepository {
  final live = StreamController<LivePosition>.broadcast(sync: true);
  final reconnected = StreamController<void>.broadcast(sync: true);
  Future<List<Vehicle>> Function() onList = () async => [];
  Future<List<VehiclePosition>> Function() onHistory = () async => [];
  Completer<void>? holdCreate;
  ApiException? failure;

  @override
  Future<List<Vehicle>> list() => onList();
  @override
  Future<CreatedVehicle> create({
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
  @override
  Future<List<VehiclePosition>> history(int id) => onHistory();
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
  Future<Alert> acknowledge(int id) async =>
      failure == null ? alert(id, open: false) : throw failure!;
  @override
  Stream<Alert> get liveAlerts => live.stream;
  @override
  Stream<void> get onReconnected => const Stream.empty();
}

class FakeGeofences implements GeofenceRepository {
  List<Geofence> items = [];
  ApiException? failure;

  @override
  Future<List<Geofence>> list() async => items;
  @override
  Future<Geofence> create({
    required String name,
    required List<LatLng> boundary,
    required bool alertOnEnter,
    required bool alertOnExit,
  }) async => failure == null
      ? Geofence(
          id: 99,
          name: name,
          boundary: boundary,
          alertOnEnter: alertOnEnter,
          alertOnExit: alertOnExit,
          active: true,
        )
      : throw failure!;
  @override
  Future<Geofence> update(Geofence g) async => g;
  @override
  Future<void> deactivate(int id) async {}
}
