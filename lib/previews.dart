/// Las pantallas con datos de ejemplo, para el Widget Previewer: `flutter widget-preview start`.
/// La app no importa este archivo.
library;

import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'features/alerts/domain/alert.dart';
import 'features/alerts/domain/alert_repository.dart';
import 'features/alerts/presentation/alerts_cubit.dart';
import 'features/alerts/presentation/alerts_page.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/geofences/domain/geofence.dart';
import 'features/geofences/domain/geofence_repository.dart';
import 'features/geofences/presentation/geofences_cubit.dart';
import 'features/geofences/presentation/geofences_page.dart';
import 'features/vehicles/domain/vehicle.dart';
import 'features/vehicles/domain/vehicle_repository.dart';
import 'features/vehicles/presentation/fleet_cubit.dart';
import 'features/vehicles/presentation/map_page.dart';
import 'features/vehicles/presentation/vehicle_detail_page.dart';
import 'features/vehicles/presentation/vehicle_form_page.dart';
import 'features/vehicles/presentation/vehicles_page.dart';

@ScreenPreview('Inicio de sesión')
Widget loginPreview() => const LoginPage();

@ScreenPreview('Mapa')
Widget mapPreview() => const MapPage();

@ScreenPreview('Vehículos')
Widget vehiclesPreview() => const VehiclesPage();

@ScreenPreview('Detalle de vehículo')
Widget vehicleDetailPreview() => const VehicleDetailPage(id: 1);

@ScreenPreview('Nuevo vehículo')
Widget vehicleFormPreview() => const VehicleFormPage();

@ScreenPreview('Geocercas')
Widget geofencesPreview() => const GeofencesPage();

@ScreenPreview('Alertas')
Widget alertsPreview() => const AlertsPage();

/// Cada pantalla en un teléfono, en claro y en oscuro.
final class ScreenPreview extends MultiPreview {
  const ScreenPreview(this.screen);

  final String screen;

  @override
  List<Preview> get previews => [
    for (final brightness in Brightness.values)
      Preview(
        group: screen,
        name: brightness == Brightness.light ? 'Claro' : 'Oscuro',
        size: const Size(390, 844),
        brightness: brightness,
        wrapper: previewApp,
      ),
  ];
}

/// Lo que las pantallas esperan encontrar encima: repositorios, cubits cargados y la app.
Widget previewApp(Widget child) => MultiRepositoryProvider(
  providers: [
    RepositoryProvider<AuthRepository>(create: (_) => _Auth()),
    RepositoryProvider<VehicleRepository>(create: (_) => _Vehicles()),
    RepositoryProvider<AlertRepository>(create: (_) => _Alerts()),
    RepositoryProvider<GeofenceRepository>(create: (_) => _Geofences()),
  ],
  child: MultiBlocProvider(
    providers: [
      BlocProvider(create: (c) => FleetCubit(c.read<VehicleRepository>())..load()),
      BlocProvider(create: (c) => GeofencesCubit(c.read<GeofenceRepository>())..load()),
      BlocProvider(create: (c) => AlertsCubit(c.read<AlertRepository>())..load()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // El previsualizador envuelve cada tarjeta en su propio ListTileTheme: se repone el de la app.
      builder: (context, screen) =>
          ListTileTheme(data: Theme.of(context).listTileTheme, child: screen!),
      home: child,
    ),
  ),
);

final _date = DateTime.utc(2026, 12, 23, 15, 30);

VehiclePosition _position(double lat, double lng, {required double speed}) =>
    VehiclePosition(point: LatLng(lat, lng), recordedAt: _date, speedKmh: speed, heading: 45);

class _Auth implements AuthRepository {
  @override
  Future<void> login(String email, String password) async {}
  @override
  Future<void> logout() async {}
}

class _Vehicles implements VehicleRepository {
  @override
  Future<List<Vehicle>> list() async => [
    Vehicle(
      id: 1,
      plate: 'BBCL23',
      name: 'Camión reparto norte',
      speedLimitKmh: 80,
      active: true,
      lastPosition: _position(-33.43, -70.65, speed: 96),
    ),
    Vehicle(
      id: 2,
      plate: 'FGHJ45',
      name: 'Furgón centro',
      speedLimitKmh: 60,
      active: true,
      lastPosition: _position(-33.46, -70.62, speed: 38),
    ),
    const Vehicle(id: 3, plate: 'KLPR67', name: 'Camioneta', speedLimitKmh: 100, active: true),
    const Vehicle(id: 4, plate: 'STVW89', name: 'Grúa', speedLimitKmh: 50, active: false),
  ];
  @override
  Future<List<VehiclePosition>> history(int id) async => [
    _position(-33.43, -70.65, speed: 96),
    _position(-33.44, -70.66, speed: 72),
    _position(-33.455, -70.655, speed: 40),
  ];
  @override
  Future<CreatedVehicle> create({
    required String plate,
    required String name,
    required double speedLimitKmh,
  }) async => (
    vehicle: Vehicle(id: 9, plate: plate, name: name, speedLimitKmh: speedLimitKmh, active: true),
    deviceKey: 'clave-de-ejemplo',
  );
  @override
  Future<Vehicle> update(Vehicle vehicle) async => vehicle;
  @override
  Future<void> deactivate(int id) async {}
  @override
  Stream<LivePosition> get livePositions => const Stream.empty();
  @override
  Stream<void> get onReconnected => const Stream.empty();
}

class _Alerts implements AlertRepository {
  final _all = [
    Alert(
      id: 3,
      type: AlertType.overspeed,
      vehicleId: 1,
      message: 'BBCL23 superó su límite de velocidad: 96 km/h de un máximo de 80 km/h',
      createdAt: _date,
    ),
    Alert(
      id: 2,
      type: AlertType.geofenceExit,
      vehicleId: 2,
      message: 'FGHJ45 salió de Bodega central',
      createdAt: _date,
    ),
    Alert(
      id: 1,
      type: AlertType.geofenceEnter,
      vehicleId: 2,
      message: 'FGHJ45 entró a Bodega central',
      createdAt: _date,
      acknowledgedAt: _date,
    ),
  ];

  @override
  Future<List<Alert>> list({required bool onlyOpen}) async =>
      onlyOpen ? _all.where((a) => a.isOpen).toList() : _all;
  @override
  Future<Alert> acknowledge(int id) async => _all.firstWhere((a) => a.id == id);
  @override
  Stream<Alert> get liveAlerts => const Stream.empty();
  @override
  Stream<void> get onReconnected => const Stream.empty();
}

class _Geofences implements GeofenceRepository {
  static const _boundary = [
    LatLng(-33.44, -70.66),
    LatLng(-33.44, -70.63),
    LatLng(-33.465, -70.645),
  ];

  @override
  Future<List<Geofence>> list() async => const [
    Geofence(
      id: 1,
      name: 'Bodega central',
      boundary: _boundary,
      alertOnEnter: true,
      alertOnExit: true,
      active: true,
    ),
    Geofence(
      id: 2,
      name: 'Zona antigua',
      boundary: _boundary,
      alertOnEnter: true,
      alertOnExit: false,
      active: false,
    ),
  ];
  @override
  Future<Geofence> create({
    required String name,
    required List<LatLng> boundary,
    required bool alertOnEnter,
    required bool alertOnExit,
  }) async => Geofence(
    id: 9,
    name: name,
    boundary: boundary,
    alertOnEnter: alertOnEnter,
    alertOnExit: alertOnExit,
    active: true,
  );
  @override
  Future<Geofence> update(Geofence geofence) async => geofence;
  @override
  Future<void> deactivate(int id) async {}
}
