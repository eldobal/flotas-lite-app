/// Las pantallas con datos de ejemplo, para el Widget Previewer: `flutter widget-preview start`.
/// La app no importa este archivo.
library;

import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'core/session/access.dart';
import 'core/theme.dart';
import 'features/alerts/domain/alert.dart';
import 'features/alerts/domain/alert_repository.dart';
import 'features/alerts/presentation/alerts_cubit.dart';
import 'features/alerts/presentation/alerts_page.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/change_password_page.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/geofences/domain/geofence.dart';
import 'features/geofences/domain/geofence_repository.dart';
import 'features/geofences/presentation/geofence_editor_page.dart';
import 'features/geofences/presentation/geofences_cubit.dart';
import 'features/geofences/presentation/geofences_page.dart';
import 'features/users/domain/app_user.dart';
import 'features/users/domain/user_repository.dart';
import 'features/users/presentation/user_form_page.dart';
import 'features/users/presentation/users_cubit.dart';
import 'features/users/presentation/users_page.dart';
import 'features/vehicles/domain/trip.dart';
import 'features/vehicles/domain/vehicle.dart';
import 'features/vehicles/domain/vehicle_repository.dart';
import 'features/vehicles/presentation/fleet_cubit.dart';
import 'features/vehicles/presentation/map_page.dart';
import 'features/vehicles/presentation/route_page.dart';
import 'features/vehicles/presentation/trips_page.dart';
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

@ScreenPreview('Viajes')
Widget tripsPreview() => const TripsPage(id: 1);

@ScreenPreview('Recorrido de un viaje')
Widget routePreview() => RoutePage(
  id: 1,
  trip: Trip(
    // Las posiciones de ejemplo empiezan 30 minutos antes de las 15:30: el recorrido se ve parcial.
    start: _date.subtract(const Duration(minutes: 42)),
    end: _date,
    distanceKm: 14.1,
    maxSpeedKmh: 96,
  ),
);

@ScreenPreview('Nuevo vehículo')
Widget vehicleFormPreview() => const VehicleFormPage();

@ScreenPreview('Editar vehículo')
Widget vehicleEditPreview() => Builder(
  // El formulario lee el vehículo al abrirse: hay que esperar a que cargue la lista.
  builder: (context) => context.watch<FleetCubit>().state.items.isEmpty
      ? const SizedBox()
      : const VehicleFormPage(id: 1),
);

@ScreenPreview('Geocercas')
Widget geofencesPreview() => const GeofencesPage();

@ScreenPreview('Editar geocerca')
Widget geofenceEditorPreview() => Builder(
  // El editor lee la geocerca al abrirse: hay que esperar a que cargue la lista.
  builder: (context) => context.watch<GeofencesCubit>().state.items.isEmpty
      ? const SizedBox()
      : const GeofenceEditorPage(id: 1),
);

@ScreenPreview('Alertas')
Widget alertsPreview() => const AlertsPage();

@ScreenPreview('Cambiar clave')
Widget changePasswordPreview() => const ChangePasswordPage();

@ScreenPreview('Usuarios')
Widget usersPreview() => const UsersPage();

@ScreenPreview('Nuevo usuario')
Widget userFormPreview() => const UserFormPage();

@ScreenPreview('Editar usuario')
Widget userEditPreview() => const UserFormPage(id: 2);

@ScreenPreview('Conductor: mapa')
Widget driverMapPreview() => _driver(const MapPage());

@ScreenPreview('Conductor: vehículos')
Widget driverVehiclesPreview() => _driver(const VehiclesPage());

@ScreenPreview('Conductor: detalle')
Widget driverDetailPreview() => _driver(const VehicleDetailPage(id: 1));

@ScreenPreview('Conductor: alertas')
Widget driverAlertsPreview() => _driver(const AlertsPage());

@ScreenPreview('Conductor sin vehículo: mapa')
Widget noVehicleMapPreview() => _driver(const MapPage(), vehicleId: null);

@ScreenPreview('Conductor sin vehículo: vehículos')
Widget noVehicleListPreview() => _driver(const VehiclesPage(), vehicleId: null);

/// La pantalla como la ve un conductor, con un vehículo como máximo.
Widget _driver(Widget screen, {int? vehicleId = 1}) => RepositoryProvider.value(
  value: Access.driver(vehicleId),
  child: BlocProvider(
    create: (_) => FleetCubit(_Vehicles(only: (id) => id == vehicleId), now: () => _date)..load(),
    child: screen,
  ),
);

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
    RepositoryProvider.value(value: const Access.admin()),
    RepositoryProvider<AuthRepository>(create: (_) => _Auth()),
    RepositoryProvider<VehicleRepository>(create: (_) => _Vehicles()),
    RepositoryProvider<AlertRepository>(create: (_) => _Alerts()),
    RepositoryProvider<GeofenceRepository>(create: (_) => _Geofences()),
    RepositoryProvider<UserRepository>(create: (_) => _Users()),
  ],
  child: MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (c) => FleetCubit(c.read<VehicleRepository>(), now: () => _date)..load(),
      ),
      BlocProvider(create: (c) => GeofencesCubit(c.read<GeofenceRepository>())..load()),
      BlocProvider(create: (c) => AlertsCubit(c.read<AlertRepository>())..load()),
      BlocProvider(create: (c) => UsersCubit(c.read<UserRepository>())),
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

VehiclePosition _position(double lat, double lng, {required double speed, int minutesAgo = 0}) =>
    VehiclePosition(
      point: LatLng(lat, lng),
      recordedAt: _date.subtract(Duration(minutes: minutesAgo)),
      speedKmh: speed,
      heading: 45,
    );

class _Auth implements AuthRepository {
  @override
  Future<void> login(String email, String password) async {}
  @override
  Future<void> logout() async {}
  @override
  Future<void> changePassword({required String current, required String next}) async {}
}

class _Users implements UserRepository {
  @override
  Future<List<AppUser>> list() async => const [
    AppUser(
      id: 2,
      email: 'ana.perez@transportes-ejemplo.cl',
      name: 'Ana Pérez',
      isAdmin: false,
      vehicleId: 1,
      active: true,
    ),
    AppUser(
      id: 3,
      email: 'bruno@ejemplo.cl',
      name: 'Bruno Soto',
      isAdmin: false,
      vehicleId: null,
      active: false,
    ),
    AppUser(
      id: 1,
      email: 'carla@ejemplo.cl',
      name: 'Carla Díaz',
      isAdmin: true,
      vehicleId: null,
      active: true,
    ),
  ];
  @override
  Future<AppUser> create({
    required String email,
    required String name,
    required String password,
    required bool isAdmin,
    required int? vehicleId,
  }) async => AppUser(
    id: 9,
    email: email,
    name: name,
    isAdmin: isAdmin,
    vehicleId: vehicleId,
    active: true,
  );
  @override
  Future<AppUser> update(AppUser user) async => user;
  @override
  Future<void> resetPassword(int id, String password) async {}
}

class _Vehicles implements VehicleRepository {
  _Vehicles({this.only = _all});

  final bool Function(int id) only;
  static bool _all(int _) => true;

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
  ].where((v) => only(v.id)).toList();
  @override
  Future<List<VehiclePosition>> history(int id) async => [
    _position(-33.43, -70.65, speed: 96),
    _position(-33.44, -70.66, speed: 72),
    _position(-33.455, -70.655, speed: 40),
  ];
  @override
  Future<List<TripEvent>> trips(int id, {required DateTime from, required DateTime to}) async {
    DateTime at(int hour, int minute) => from.add(Duration(hours: hour, minutes: minute));
    return [
      Trip(start: at(8, 10), end: at(8, 52), distanceKm: 14.1, maxSpeedKmh: 58),
      Stop(start: at(8, 52), end: at(10, 42)),
      Trip(start: at(10, 42), end: at(11, 27), distanceKm: 16.8, maxSpeedKmh: 96),
    ];
  }

  @override
  Future<List<VehiclePosition>> route(
    int id, {
    required DateTime from,
    required DateTime to,
  }) async => [
    _position(-33.43, -70.65, speed: 96),
    _position(-33.44, -70.66, speed: 72, minutesAgo: 15),
    _position(-33.455, -70.655, speed: 40, minutesAgo: 30),
  ];

  @override
  Future<VehicleWithKey> create({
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
  Future<VehicleWithKey> regenerateKey(int id) async =>
      (vehicle: (await list()).firstWhere((v) => v.id == id), deviceKey: 'clave-de-ejemplo');
  @override
  Stream<LivePosition> get livePositions => const Stream.empty();
  @override
  Stream<void> get onReconnected => const Stream.empty();
}

class _Alerts implements AlertRepository {
  final _all = [
    Alert(
      id: 4,
      type: AlertType.noSignal,
      vehicleId: 3,
      message: 'KLPR67 sin señal hace 5 min',
      occurredAt: _date,
      createdAt: _date,
    ),
    Alert(
      id: 3,
      type: AlertType.overspeed,
      vehicleId: 1,
      message: 'BBCL23 superó su límite de velocidad: 96 km/h de un máximo de 80 km/h',
      occurredAt: _date,
      createdAt: _date,
    ),
    Alert(
      id: 2,
      type: AlertType.geofenceExit,
      vehicleId: 2,
      message: 'FGHJ45 salió de Bodega central',
      // Su GPS estuvo sin conexión.
      occurredAt: _date.subtract(const Duration(hours: 4)),
      createdAt: _date,
    ),
    Alert(
      id: 1,
      type: AlertType.geofenceEnter,
      vehicleId: 2,
      message: 'FGHJ45 entró a Bodega central',
      occurredAt: _date,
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
  Future<List<Alert>> acknowledgeAll(List<int> ids) async =>
      _all.where((a) => ids.contains(a.id)).toList();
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
      boundary: [
        LatLng(-33.47, -70.69),
        LatLng(-33.468, -70.665),
        LatLng(-33.485, -70.66),
        LatLng(-33.49, -70.68),
      ],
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
  @override
  Stream<void> get onReconnected => const Stream.empty();
}
