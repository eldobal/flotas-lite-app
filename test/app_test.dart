import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flotas_lite_app/app.dart';
import 'package:flotas_lite_app/core/format.dart';
import 'package:flotas_lite_app/core/live/live_client.dart';
import 'package:flotas_lite_app/core/network/api_exception.dart';
import 'package:flotas_lite_app/core/router.dart';
import 'package:flotas_lite_app/core/session/access.dart';
import 'package:flotas_lite_app/core/session/session_manager.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert_repository.dart';
import 'package:flotas_lite_app/features/auth/domain/auth_repository.dart';
import 'package:flotas_lite_app/features/geofences/domain/geofence_repository.dart';
import 'package:flotas_lite_app/features/users/domain/user_repository.dart';
import 'package:flotas_lite_app/features/vehicles/domain/trip.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle_repository.dart';
import 'package:flotas_lite_app/features/vehicles/presentation/speed_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'fakes.dart';

class MockLive extends Mock implements LiveClient {}

class FakeSession extends ChangeNotifier implements SessionManager {
  @override
  bool isLoggedIn = false;

  Access _access = const Access.admin();

  @override
  Access? get access => isLoggedIn ? _access : null;
  set access(Access? value) {
    _access = value!;
    notifyListeners();
  }

  void set({required bool loggedIn}) {
    isLoggedIn = loggedIn;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuth implements AuthRepository {
  FakeAuth(this.session);
  final FakeSession session;

  @override
  Future<void> login(String email, String password) async {
    if (password != 'correcta') throw const ApiException('Correo o contraseña incorrectos');
    session.set(loggedIn: true);
  }

  @override
  Future<void> logout() async => session.set(loggedIn: false);

  ApiException? failure;

  /// Lo que recibió el servidor en cada cambio de clave.
  final changes = <(String, String)>[];
  Completer<void>? holdChange;

  @override
  Future<void> changePassword({required String current, required String next}) async {
    changes.add((current, next));
    await holdChange?.future;
    if (failure case final f?) throw f;
    if (session.isLoggedIn) await logout();
  }
}

void main() {
  late FakeSession session;
  late FakeVehicles vehicles;
  late FakeAlerts alerts;
  late FakeGeofences geofences;
  late FakeUsers users;
  late FakeAuth auth;
  late MockLive live;

  late ValueNotifier<bool> offline;
  late DateTime now;

  setUp(() {
    session = FakeSession();
    vehicles = FakeVehicles()..onList = () async => [vehicle(1, 'AAAA11')];
    alerts = FakeAlerts()..onList = (_) async => [alert(1), alert(2)];
    geofences = FakeGeofences();
    users = FakeUsers();
    auth = FakeAuth(session);
    live = MockLive();
    offline = ValueNotifier(false);
    now = noon;
    when(() => live.offline).thenReturn(offline);
  });

  Future<void> pumpApp(WidgetTester tester, {bool settle = true}) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<LiveClient>.value(value: live),
          RepositoryProvider<AuthRepository>.value(value: auth),
          RepositoryProvider<UserRepository>.value(value: users),
          RepositoryProvider<VehicleRepository>.value(value: vehicles),
          RepositoryProvider<AlertRepository>.value(value: alerts),
          RepositoryProvider<GeofenceRepository>.value(value: geofences),
        ],
        child: FlotasApp(router: createRouter(session, now: () => now)),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  testWidgets('login con error, login correcto y cierre de sesión', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextFormField).first, 'demo@flotas.dev');
    await tester.enterText(find.byType(TextFormField).last, 'mala');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Correo o contraseña incorrectos'), findsOneWidget);
    verifyNever(() => live.start());

    await tester.enterText(find.byType(TextFormField).last, 'correcta');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    verify(() => live.start()).called(1);

    await tester.tap(find.byTooltip('Cuenta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    verify(() => live.stop()).called(1);
  });

  testWidgets('crear un vehículo muestra su clave una vez y vuelve a la lista', (tester) async {
    session.isLoggedIn = true;
    await pumpApp(tester);
    await tester.tap(find.text('Vehículos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Nuevo vehículo'));
    await tester.pumpAndSettle();

    // Las reglas locales frenan el envío.
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un nombre'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'bbbb22');
    await tester.enterText(find.byType(TextFormField).at(1), 'Furgón');
    await tester.enterText(find.byType(TextFormField).at(2), '80,5');

    // Un error del servidor en un campo se corrige y se puede volver a enviar.
    vehicles.failure = const ApiException('Revisa', fieldErrors: {'plate': 'patente rara'});
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('patente rara'), findsOneWidget);
    vehicles.failure = null;
    await tester.enterText(find.byType(TextFormField).at(0), 'cccc33');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('clave-gps'), findsOneWidget);

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      c,
    ) async {
      if (c.method == 'Clipboard.setData') copied = (c.arguments as Map)['text'] as String;
      return null;
    });
    await tester.tap(find.text('Copiar'));
    await tester.pumpAndSettle();
    expect(copied, 'clave-gps');
    expect(find.text('Copiada'), findsOneWidget);

    await tester.tap(find.text('Ya la guardé'));
    await tester.pumpAndSettle();
    expect(find.text('CCCC33'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    // La sesión compartida sigue siendo la misma al abrir y cerrar pantallas.
    verify(() => live.start()).called(1);
  });

  testWidgets('volver atrás mientras se crea un vehículo no pierde su clave', (tester) async {
    session.isLoggedIn = true;
    vehicles.holdCreate = Completer();
    await pumpApp(tester);
    await tester.tap(find.text('Vehículos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Nuevo vehículo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'bbbb22');
    await tester.enterText(find.byType(TextFormField).at(1), 'Furgón');
    await tester.enterText(find.byType(TextFormField).at(2), '80');
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    await tester.binding.handlePopRoute();
    // Sin pumpAndSettle: el indicador de envío nunca se detiene. Hay que terminar la animación de salida.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    vehicles.holdCreate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('clave-gps'), findsOneWidget);
  });

  testWidgets('si reconocer falla, se avisa y la alerta sigue pendiente', (tester) async {
    session.isLoggedIn = true;
    alerts.failure = const ApiException('No se pudo reconocer');
    await pumpApp(tester);
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reconocer').first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(SnackBar, 'No se pudo reconocer'), findsOneWidget);
    expect(find.text('Reconocer'), findsNWidgets(2));
  });

  for (final textScale in [1.0, 1.5]) {
    testWidgets('el mapa desliza hasta el vehículo y lo sigue (letra $textScale)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      session.isLoggedIn = true;
      vehicles.onList = () async => [vehicle(1, 'AAAA11', position: positionAt(0))];
      await pumpApp(tester);
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!;
      final marker = find.byKey(const ValueKey(1));
      final zoom = map.camera.zoom;

      void expectCentered() {
        // Entre el encabezado (56) y el borde superior de la hoja.
        final sheetTop = tester.getRect(find.byType(BottomSheet)).top;
        expect(tester.getCenter(marker).dx, moreOrLessEquals(195, epsilon: 1));
        expect(tester.getCenter(marker).dy, moreOrLessEquals((56 + sheetTop) / 2, epsilon: 1));
        expect(map.camera.zoom, zoom);
      }

      // Al tocar: a los 100 ms el mapa va a medio camino, y a los 500 ms ya está centrado.
      final start = map.camera.center;
      await tester.tap(marker);
      // El primer cuadro del deslizado marca el inicio: se cuentan los 100 ms desde ahí.
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final midway = map.camera.center;
      await tester.pumpAndSettle();
      final end = map.camera.center;
      expectCentered();
      expect(midway.latitude, greaterThan(math.min(start.latitude, end.latitude)));
      expect(midway.latitude, lessThan(math.max(start.latitude, end.latitude)));

      // Una posición al norte, con la hoja abierta: el mapa sube sin retroceder ni un cuadro.
      vehicles.live.add((vehicleId: 1, position: positionAt(1, lat: -33.39)));
      await tester.pump();
      var previous = map.camera.center.latitude;
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(map.camera.center.latitude, greaterThanOrEqualTo(previous - 1e-9));
        previous = map.camera.center.latitude;
      }
      await tester.pumpAndSettle();
      expectCentered();
      expect(map.camera.center.latitude, greaterThan(end.latitude));
    });
  }

  testWidgets('cerrar la hoja a mitad del deslizado detiene el mapa', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    session.isLoggedIn = true;
    vehicles.onList = () async => [vehicle(1, 'AAAA11', position: positionAt(0))];
    await pumpApp(tester);
    final map = tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!;

    await tester.tap(find.byKey(const ValueKey(1)));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(const Offset(10, 10));
    while (find.byType(BottomSheet).evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final closedAt = map.camera.center;
    await tester.pumpAndSettle();
    expect(map.camera.center, closedAt);
  });

  testWidgets('en el detalle, tocar el vehículo lo acerca y lo sigue hasta mover el mapa', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    session.isLoggedIn = true;
    vehicles.onList = () async => [vehicle(1, 'AAAA11', position: positionAt(0))];
    vehicles.onHistory = () async => [positionAt(0), positionAt(-10, lat: -33.45)];
    await pumpApp(tester);
    await tester.tap(find.text('Vehículos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AAAA11'));
    await tester.pumpAndSettle();
    final map = tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!;
    final marker = find.byKey(const ValueKey(1));
    final zoom = map.camera.zoom;

    Future<void> live(int minute, double lat) async {
      vehicles.live.add((vehicleId: 1, position: positionAt(minute, lat: lat)));
      await tester.pumpAndSettle();
    }

    void expectCentered([double? expected]) {
      final middle = tester.getCenter(find.byType(FlutterMap));
      expect(tester.getCenter(marker).dx, moreOrLessEquals(middle.dx, epsilon: 1));
      expect(tester.getCenter(marker).dy, moreOrLessEquals(middle.dy, epsilon: 1));
      expect(map.camera.zoom, moreOrLessEquals(expected ?? zoom + 1));
    }

    // Sin tocar el marcador el mapa no se mueve.
    var still = map.camera.center;
    await live(1, -33.41);
    expect(map.camera.center, still);

    // Una posición a mitad del acercamiento no lo deja a medias.
    await tester.tap(marker);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(map.camera.zoom, allOf(greaterThan(zoom), lessThan(zoom + 1)));
    await live(2, -33.42);
    expectCentered();
    await live(3, -33.43);
    expectCentered();
    await tester.tap(marker);
    await tester.pumpAndSettle();
    expectCentered();

    // Arrastrar a mitad de un deslizado lo detiene y deja de seguir.
    vehicles.live.add((vehicleId: 1, position: positionAt(4, lat: -33.44)));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(find.byType(FlutterMap), const Offset(60, -60));
    await tester.pump();
    still = map.camera.center;
    await tester.pumpAndSettle();
    expect(map.camera.center, still);
    // Poco: el marcador tiene que seguir a la vista para volver a tocarlo.
    await live(5, -33.4402);
    expect(map.camera.center, still);

    // Volver a tocar lo retoma, con un nivel más.
    await tester.tap(marker);
    await tester.pumpAndSettle();
    expectCentered(zoom + 2);

    // También si se toca mientras el mapa sigue deslizándose por inercia.
    await tester.fling(find.byType(FlutterMap), const Offset(30, 30), 900);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(marker);
    await tester.pumpAndSettle();
    expectCentered(zoom + 3);
    await live(6, -33.4412);
    expectCentered(zoom + 3);
  });

  testWidgets('un vehículo sin señal se avisa solo y se recupera al llegar una posición', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    session.isLoggedIn = true;
    // Va a 50 km/h con un límite de 40: también está excedido.
    vehicles.onList = () async => [
      vehicle(1, 'AAAA11', position: positionAt(0)).copyWith(speedLimitKmh: 40),
    ];
    await pumpApp(tester);
    Finder marker(String label) =>
        find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
    expect(marker('AAAA11, exceso de velocidad'), findsOneWidget);

    // Pasa el umbral y no llega nada: el aviso aparece con el siguiente tic.
    now = noon.add(const Duration(minutes: 5, seconds: 1));
    await tester.pump(const Duration(seconds: 30));
    expect(marker('AAAA11, sin señal'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey(1)));
    await tester.pumpAndSettle();
    expect(find.text('Sin señal desde hace 5 min'), findsOneWidget);
    expect(find.textContaining('km/h', findRichText: true), findsNothing);
    expect(find.textContaining('Última posición'), findsOneWidget);

    offline.value = true;
    await tester.pump();
    expect(find.text('Sin datos desde hace 5 min'), findsOneWidget);

    await tester.tapAt(const Offset(10, 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vehículos'));
    await tester.pumpAndSettle();
    expect(find.text('Sin datos desde hace 5 min'), findsOneWidget);

    offline.value = false;
    await tester.pump();
    expect(find.text('Sin señal hace 5 min'), findsOneWidget);
    expect(find.byType(SpeedBar), findsNothing);

    vehicles.live.add((vehicleId: 1, position: positionAt(5)));
    await tester.pumpAndSettle();
    expect(find.text('50 km/h'), findsOneWidget);
    expect(find.byType(SpeedBar), findsOneWidget);

    // Sin conexión y con la posición reciente no hay nada que avisar.
    offline.value = true;
    await tester.pumpAndSettle();
    expect(find.text('50 km/h'), findsOneWidget);
  });

  testWidgets('al recargar, la hora se pone al día sin esperar al reloj', (tester) async {
    session.isLoggedIn = true;
    vehicles.onList = () async => [vehicle(1, 'AAAA11', position: positionAt(0))];
    await pumpApp(tester);

    // Una hora en segundo plano: el Timer no corrió y el GPS calló a los 40 minutos.
    now = noon.add(const Duration(minutes: 60));
    vehicles.onList = () async => [vehicle(1, 'AAAA11', position: positionAt(40))];
    vehicles.reconnected.add(null);
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'AAAA11, sin señal'),
      findsOneWidget,
    );
  });

  testWidgets('la lista pasa de minutos a horas y días sin señal', (tester) async {
    session.isLoggedIn = true;
    vehicles.onList = () async => [vehicle(1, 'AAAA11', position: positionAt(0))];
    await pumpApp(tester);

    await tester.tap(find.text('Vehículos'));
    await tester.pumpAndSettle();
    now = noon.add(const Duration(hours: 3, minutes: 10));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Sin señal hace 3 h'), findsOneWidget);

    now = noon.add(const Duration(hours: 49));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Sin señal hace 2 días'), findsOneWidget);
  });

  testWidgets('el encabezado del mapa resume la flota y sigue al reloj y a la conexión', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    session.isLoggedIn = true;
    final list = Completer<List<Vehicle>>();
    vehicles.onList = () => list.future;
    await pumpApp(tester, settle: false);
    await tester.pump();
    expect(find.text('Mapa'), findsNWidgets(2)); // El encabezado y la pestaña.

    list.complete([
      vehicle(1, 'AAAA11', position: positionAt(0)),
      vehicle(2, 'BBBB22', position: positionAt(3)),
      vehicle(3, 'CCCC33', position: positionAt(3)),
      vehicle(4, 'DDDD44'),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('3 vehículos · todos con señal'), findsOneWidget);
    offline.value = true;
    await tester.pump();
    expect(find.text('3 vehículos · todos con señal'), findsOneWidget);
    offline.value = false;

    now = noon.add(const Duration(minutes: 5, seconds: 1));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('3 vehículos · 1 sin señal'), findsOneWidget);

    offline.value = true;
    await tester.pump();
    expect(find.text('3 vehículos · 1 sin datos'), findsOneWidget);
    offline.value = false;
    await tester.pump();
    expect(find.text('3 vehículos · 1 sin señal'), findsOneWidget);

    // Una posición en vivo cambia el resumen sin esperar al reloj.
    vehicles.live.add((vehicleId: 1, position: positionAt(5)));
    await tester.pumpAndSettle();
    expect(find.text('3 vehículos · todos con señal'), findsOneWidget);
  });

  testWidgets('sin vehículos en el mapa o con la carga fallida, el encabezado no inventa', (
    tester,
  ) async {
    session.isLoggedIn = true;
    vehicles.onList = () async => throw const ApiException('Sin conexión');
    await pumpApp(tester);
    expect(find.text('Mapa'), findsNWidgets(2));

    vehicles.onList = () async => [vehicle(1, 'AAAA11')];
    vehicles.reconnected.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Sin vehículos en el mapa'), findsOneWidget);
  });

  testWidgets('las pendientes se cuentan, se reconocen y llevan al vehículo', (tester) async {
    session.isLoggedIn = true;
    await pumpApp(tester);
    expect(find.descendant(of: find.byType(Badge), matching: find.text('2')), findsOneWidget);

    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reconocer').first);
    await tester.pumpAndSettle();
    expect(find.text('Alerta 2'), findsNothing);
    expect(find.descendant(of: find.byType(Badge), matching: find.text('1')), findsOneWidget);

    await tester.tap(find.text('Alerta 1'));
    await tester.pumpAndSettle();
    expect(find.text('AAAA11'), findsOneWidget);
    expect(find.text('Este vehículo aún no tiene historial.'), findsOneWidget);
  });

  testWidgets('la que reconoce otra persona sale de pendientes y del contador', (tester) async {
    session.isLoggedIn = true;
    await pumpApp(tester);
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    alerts.live.add(alert(2, open: false));
    await tester.pumpAndSettle();
    expect(find.text('Alerta 2'), findsNothing);
    expect(find.descendant(of: find.byType(Badge), matching: find.text('1')), findsOneWidget);
    await tester.tap(find.text('Todas'));
    await tester.pumpAndSettle();
    final tile = find.ancestor(of: find.text('Alerta 2'), matching: find.byType(Card));
    expect(find.descendant(of: tile, matching: find.byIcon(Icons.check)), findsOneWidget);
  });

  testWidgets('una alerta que llegó tarde dice cuándo pasó y cuándo llegó', (tester) async {
    session.isLoggedIn = true;
    alerts.onList = (_) async => [
      alert(3, delay: const Duration(hours: 4)),
      alert(2, delay: const Duration(days: 2)),
      alert(1, delay: const Duration(seconds: 3)),
    ];
    await pumpApp(tester);
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Alerta 1'));
    final happened = formatDateTime(context, noon.subtract(const Duration(hours: 4)));
    expect(find.text('$happened\nLlegó a las ${formatTime(context, noon)}'), findsOneWidget);
    // De otro día, con la fecha.
    expect(find.textContaining('Llegó el ${formatDateTime(context, noon)}'), findsOneWidget);
    expect(find.textContaining('Llegó'), findsNWidgets(2));
  });

  testWidgets('una alerta sin señal llega en vivo con su ícono y se reconoce', (tester) async {
    session.isLoggedIn = true;
    await pumpApp(tester);
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.sensors_off), findsNothing);

    alerts.live.add(alert(3, type: AlertType.noSignal));
    await tester.pumpAndSettle();
    final tile = find.ancestor(of: find.text('Alerta 3'), matching: find.byType(Card));
    expect(find.descendant(of: tile, matching: find.byIcon(Icons.sensors_off)), findsOneWidget);
    expect(find.descendant(of: find.byType(Badge), matching: find.text('3')), findsOneWidget);

    await tester.tap(find.descendant(of: tile, matching: find.text('Reconocer')));
    await tester.pumpAndSettle();
    expect(find.text('Alerta 3'), findsNothing);
  });

  testWidgets('una alerta que llega mientras se reconoce otra no reinicia su envío', (
    tester,
  ) async {
    session.isLoggedIn = true;
    await pumpApp(tester);
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    final button = find.descendant(
      of: find.ancestor(of: find.text('Alerta 2'), matching: find.byType(Card)),
      matching: find.byType(TextButton),
    );
    final hold = alerts.holdAcknowledge = Completer();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(button).enabled, isFalse);

    alerts.live.add(alert(3));
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(button).enabled, isFalse);

    alerts.failure = const ApiException('No se pudo reconocer');
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(SnackBar, 'No se pudo reconocer'), findsOneWidget);
    expect(tester.widget<TextButton>(button).enabled, isTrue);
  });

  testWidgets('una posición solo rehace su vehículo, y nada mientras no se ve', (tester) async {
    session.isLoggedIn = true;
    vehicles.onList = () async => [
      vehicle(1, 'AAAA11', position: positionAt(0)),
      vehicle(2, 'BBBB22', position: positionAt(0, lat: -33.5)),
    ];
    await pumpApp(tester);
    MarkerLayer layer() =>
        tester.widget<MarkerLayer>(find.byType(MarkerLayer, skipOffstage: false).first);
    Future<void> move(int minute) async {
      vehicles.live.add((vehicleId: 1, position: positionAt(minute)));
      await tester.pumpAndSettle();
    }

    final tiles = tester.widget(find.byType(TileLayer));
    final before = layer();
    await move(1);
    final after = layer();
    expect(after.markers[0], isNot(same(before.markers[0])));
    expect(after.markers[1], same(before.markers[1]));
    expect(tester.widget(find.byType(TileLayer)), same(tiles));

    // En otra pestaña el mapa sigue montado, pero espera.
    await tester.tap(find.text('Vehículos'));
    await tester.pumpAndSettle();
    final hidden = layer();
    Widget card(String plate) =>
        tester.widget(find.ancestor(of: find.text(plate), matching: find.byType(MergeSemantics)));
    final (first, second) = (card('AAAA11'), card('BBBB22'));
    await move(2);
    expect(layer(), same(hidden));
    expect(card('AAAA11'), isNot(same(first)));
    expect(card('BBBB22'), same(second));

    // Al volver se pone al día.
    await tester.tap(find.text('Mapa'));
    await tester.pumpAndSettle();
    expect(layer().markers[0], isNot(same(hidden.markers[0])));
  });

  testWidgets('un límite mayor que 400 se avisa en su campo y no se envía', (tester) async {
    session.isLoggedIn = true;
    await pumpApp(tester);
    await tester.tap(find.text('Vehículos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Nuevo vehículo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'bbbb22');
    await tester.enterText(find.byType(TextFormField).at(1), 'Furgón');
    await tester.enterText(find.byType(TextFormField).at(2), '400,5');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Máximo 400 km/h'), findsOneWidget);
    expect(find.text('clave-gps'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('AAAA11'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(2), '400,5');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Máximo 400 km/h'), findsOneWidget);

    // Al guardar bien, el formulario se cierra.
    await tester.enterText(find.byType(TextFormField).at(2), '400');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Editar vehículo'), findsNothing);
  });

  testWidgets('editar un vehículo no lo reactiva si otra persona lo desactivó', (tester) async {
    session.isLoggedIn = true;
    await pumpApp(tester);
    await tester.tap(find.text('Vehículos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AAAA11'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    vehicles.onList = () async => [vehicle(1, 'AAAA11').copyWith(active: false)];
    await tester.enterText(find.widgetWithText(TextFormField, 'Nombre'), 'Camión norte');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Camión norte'), findsOneWidget);
    expect(find.text('Reactivar'), findsOneWidget);
  });

  testWidgets('reconocer todas marca solo las que dice la confirmación', (tester) async {
    session.isLoggedIn = true;
    await pumpApp(tester);
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reconocer todas'));
    await tester.pumpAndSettle();
    expect(find.text('Reconocer 2 alertas'), findsOneWidget);
    expect(find.textContaining('No se puede deshacer'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(alerts.acknowledged, isEmpty);

    await tester.tap(find.text('Reconocer todas'));
    await tester.pumpAndSettle();
    alerts.live.add(alert(3)); // Llega con la confirmación abierta.
    alerts.onList = (_) async => [alert(3)];
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reconocer'));
    await tester.pumpAndSettle();
    expect(alerts.acknowledged, [
      [2, 1],
    ]);
    expect(find.text('2 alertas reconocidas'), findsOneWidget);
    expect(find.text('Alerta 3'), findsOneWidget);
    expect(find.text('Alerta 1'), findsNothing);
    // Con una sola pendiente basta su propio botón.
    expect(find.text('Reconocer todas'), findsNothing);
  });

  testWidgets('avisa cuando puede haber más pendientes de las que se muestran', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    session.isLoggedIn = true;
    final all = [for (var id = 700; id > 0; id--) alert(id)];
    alerts.onList = (onlyOpen) async => all.take(onlyOpen ? 500 : 100).toList();
    await pumpApp(tester);
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    final notice = find.text('Se muestran las 500 pendientes más recientes. Puede haber más.');
    expect(notice.hitTestable(), findsOneWidget);

    await tester.tap(find.text('Todas'));
    await tester.pumpAndSettle();
    expect(notice, findsNothing);
    await tester.tap(find.text('Pendientes'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reconocer todas'));
    await tester.pumpAndSettle();
    alerts.onList = (onlyOpen) async => onlyOpen ? all.skip(500).toList() : const [];
    await tester.tap(find.widgetWithText(FilledButton, 'Reconocer'));
    await tester.pumpAndSettle();
    expect(alerts.acknowledged.single, hasLength(500));
    expect(notice, findsNothing);
    expect(find.text('Alerta 200'), findsOneWidget);
  });

  group('conductor', () {
    const noVehicle = 'Aún no tienes un vehículo asignado. Pídeselo a tu administrador.';

    void enter(Access access) {
      session
        ..isLoggedIn = true
        ..access = access;
    }

    /// Lo que el servidor le entrega a un conductor con ese vehículo.
    void assign(int id, String plate) {
      vehicles.onList = () async => [vehicle(id, plate, position: positionAt(0))];
    }

    testWidgets('ve tres secciones y ninguna acción de administrador', (tester) async {
      enter(const Access.driver(1));
      await pumpApp(tester);
      expect(find.text('Geocercas'), findsNothing);
      expect(find.byType(Badge), findsOneWidget);
      expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);

      await tester.tap(find.text('Alertas'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Alertas'), findsOneWidget);
      expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 2);
      expect(find.text('Pendiente'), findsNWidgets(2));
      expect(find.text('Reconocer'), findsNothing);
      expect(find.text('Reconocer todas'), findsNothing);

      await tester.tap(find.text('Alerta 1'));
      await tester.pumpAndSettle();
      expect(find.text('Viajes'), findsOneWidget);
      expect(find.byTooltip('Editar'), findsNothing);
      expect(find.text('Desactivar'), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vehículos'));
      await tester.pumpAndSettle();
      expect(find.text('AAAA11'), findsOneWidget);
      expect(find.byTooltip('Nuevo vehículo'), findsNothing);

      geofences.reconnected.add(null);
      await tester.pumpAndSettle();
      expect(geofences.listed, 0);
    });

    testWidgets('las rutas de administrador lo llevan al mapa', (tester) async {
      enter(const Access.driver(1));
      await pumpApp(tester);
      final router = GoRouter.of(tester.element(find.byType(NavigationBar)));
      for (final path in [
        '/vehicles/new',
        '/vehicles/1/edit',
        '/geofences',
        '/geofences/new',
        '/geofences/1/edit',
        '/users',
        '/users/new',
        '/users/1/edit',
      ]) {
        router.go('/vehicles');
        await tester.pumpAndSettle();
        router.go(path);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/map', reason: path);
      }
      expect(geofences.listed, 0);
    });

    testWidgets('deja de ver pendiente la que reconoce un administrador', (tester) async {
      enter(const Access.driver(1));
      await pumpApp(tester);
      await tester.tap(find.text('Alertas'));
      await tester.pumpAndSettle();
      alerts.live.add(alert(2, open: false));
      await tester.pumpAndSettle();
      expect(find.text('Pendiente'), findsOneWidget);
    });

    testWidgets('en el menú Cuenta no ve Usuarios, y al cambiar el rol se cierra', (tester) async {
      session.isLoggedIn = true;
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Cuenta'));
      await tester.pumpAndSettle();
      expect(find.text('Usuarios'), findsOneWidget);

      session.access = const Access.driver(1);
      await tester.pumpAndSettle();
      expect(find.text('Cambiar clave'), findsNothing);

      await tester.tap(find.byTooltip('Cuenta'));
      await tester.pumpAndSettle();
      expect(find.text('Usuarios'), findsNothing);
      await tester.tap(find.text('Cambiar clave'));
      await tester.pumpAndSettle();
      expect(find.text('Clave actual'), findsOneWidget);
    });

    testWidgets('sin vehículo se le explica, salvo que falle la carga', (tester) async {
      vehicles.onList = () async => [];
      enter(const Access.driver(null));
      await pumpApp(tester);
      expect(find.text(noVehicle), findsOneWidget);
      await tester.tap(find.text('Vehículos'));
      await tester.pumpAndSettle();
      expect(find.text(noVehicle), findsOneWidget);

      vehicles.onList = () async => throw noConnection;
      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();
      expect(find.text(noVehicle), findsNothing);
      expect(find.text(noConnection.message), findsOneWidget);
    });

    testWidgets('al asignarle el primer vehículo, lo ve sin tocar nada', (tester) async {
      vehicles.onList = () async => [];
      enter(const Access.driver(null));
      await pumpApp(tester);
      assign(1, 'AAAA11');
      session.access = const Access.driver(1);
      await tester.pumpAndSettle();
      expect(find.text('AAAA11'), findsOneWidget);
      expect(find.text(noVehicle), findsNothing);
      // La conexión en vivo no se reinicia.
      verify(() => live.start()).called(1);
      verifyNever(() => live.stop());
    });

    for (final fails in [false, true]) {
      testWidgets('otro vehículo cierra el detalle del anterior (falla la carga: $fails)', (
        tester,
      ) async {
        assign(1, 'AAAA11');
        enter(const Access.driver(1));
        await pumpApp(tester);
        await tester.tap(find.text('Vehículos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('AAAA11'));
        await tester.pumpAndSettle();
        expect(find.text('Viajes'), findsOneWidget);

        assign(2, 'BBBB22');
        if (fails) vehicles.onList = () async => throw noConnection;
        session.access = const Access.driver(2);
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.text('AAAA11'), findsNothing);
        expect(find.text('BBBB22'), fails ? findsNothing : findsOneWidget);
        if (fails) expect(find.text(noConnection.message), findsOneWidget);

        await tester.tap(find.text('Vehículos'));
        await tester.pumpAndSettle();
        expect(find.text('AAAA11'), findsNothing);
      });
    }

    testWidgets('otro vehículo cierra el resumen abierto en el mapa', (tester) async {
      assign(1, 'AAAA11');
      enter(const Access.driver(1));
      await pumpApp(tester);
      await tester.tap(find.text('AAAA11'));
      await tester.pumpAndSettle();
      expect(find.text('Ver detalle'), findsOneWidget);

      assign(2, 'BBBB22');
      session.access = const Access.driver(2);
      await tester.pumpAndSettle();
      expect(find.text('Ver detalle'), findsNothing);
      expect(find.text('BBBB22'), findsOneWidget);
    });

    testWidgets('al dejar de ser administrador se cierra el diálogo abierto', (tester) async {
      session.isLoggedIn = true;
      await pumpApp(tester);
      await tester.tap(find.text('Vehículos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AAAA11'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);

      session.access = const Access.driver(1);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('de administrador a conductor y de vuelta', (tester) async {
      assign(1, 'AAAA11');
      session.isLoggedIn = true;
      await pumpApp(tester);
      await tester.tap(find.text('Geocercas'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      final map = tester.getCenter(find.byType(FlutterMap));
      await tester.tapAt(map);
      // El mapa espera un posible doble toque.
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      final before = geofences.listed;

      session.access = const Access.driver(1);
      await tester.pumpAndSettle();
      expect(find.text('Descartar el dibujo'), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Geocercas'), findsNothing);
      expect(find.text('AAAA11'), findsOneWidget);
      geofences.reconnected.add(null);
      await tester.pumpAndSettle();
      expect(geofences.listed, before);

      session.access = const Access.admin();
      await tester.pumpAndSettle();
      expect(geofences.listed, before + 1);
      await tester.tap(find.text('Geocercas'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Geocercas'), findsOneWidget);
    });

    testWidgets('renovar o reconectar con el mismo acceso conserva el formulario', (tester) async {
      session.isLoggedIn = true;
      await pumpApp(tester);
      await tester.tap(find.text('Vehículos'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Nuevo vehículo'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(1), 'Furgón');
      session.access = const Access.admin();
      vehicles.reconnected.add(null);
      await tester.pumpAndSettle();
      expect(find.text('Furgón'), findsOneWidget);
    });
  });

  group('editor de geocercas', () {
    Future<void> openList(WidgetTester tester) async {
      session.isLoggedIn = true;
      await pumpApp(tester);
      await tester.tap(find.text('Geocercas'));
      await tester.pumpAndSettle();
    }

    Finder corners() => find.byWidgetPredicate(
      (w) => w is Semantics && (w.properties.label?.startsWith('Quitar esquina') ?? false),
    );

    Future<void> draw(WidgetTester tester) async {
      final center = tester.getCenter(find.byType(FlutterMap));
      for (final offset in const [Offset(-90, -60), Offset(90, -60), Offset(0, 70)]) {
        await tester.tapAt(center + offset);
        // El mapa espera por si es un doble toque.
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.pumpAndSettle();
      expect(corners(), findsNWidgets(3));
    }

    Future<void> tapSave(WidgetTester tester, String name) async {
      await tester.enterText(find.byType(TextFormField), name);
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
    }

    final question = find.text('Descartar el dibujo');

    testWidgets('salir con un dibujo pregunta; cancelar lo conserva', (tester) async {
      await openList(tester);
      await tester.tap(find.byTooltip('Nueva geocerca'));
      await tester.pumpAndSettle();
      await draw(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(question, findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(corners(), findsNWidgets(3));

      // La recarga al reconectar no toca el dibujo.
      geofences.reconnected.add(null);
      await tester.pumpAndSettle();
      expect(corners(), findsNWidgets(3));

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Descartar'));
      await tester.pumpAndSettle();
      expect(find.text('Aún no hay geocercas.'), findsOneWidget);
      expect(geofences.items, isEmpty);
    });

    testWidgets('salir sin cambiar el dibujo no pregunta', (tester) async {
      await geofences.create(
        name: 'Bodega',
        boundary: const [LatLng(-33.4, -70.6), LatLng(-33.4, -70.5), LatLng(-33.5, -70.5)],
        alertOnEnter: true,
        alertOnExit: true,
      );
      await openList(tester);
      await tester.tap(find.text('Bodega'));
      await tester.pumpAndSettle();
      expect(corners(), findsNWidgets(3));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      expect(find.text('Avisa al entrar y al salir'), findsOneWidget);
    });

    testWidgets('las esquinas se quitan de a una, la última o todas', (tester) async {
      await openList(tester);
      await tester.tap(find.byTooltip('Nueva geocerca'));
      await tester.pumpAndSettle();
      await draw(tester);

      await tester.tap(corners().first);
      await tester.pumpAndSettle();
      expect(corners(), findsNWidgets(2));
      await tester.tap(find.byTooltip('Quitar el último punto'));
      await tester.pumpAndSettle();
      expect(corners(), findsOneWidget);
      await tester.tap(find.byTooltip('Borrar el dibujo'));
      await tester.pumpAndSettle();
      expect(corners(), findsNothing);
    });

    testWidgets('los avisos se eligen, y un dibujo inválido se explica', (tester) async {
      await openList(tester);
      await tester.tap(find.byTooltip('Nueva geocerca'));
      await tester.pumpAndSettle();
      await draw(tester);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      geofences.failure = const ApiException('Revisa', fieldErrors: {'area': 'se cruza'});
      await tapSave(tester, 'Bodega');
      expect(find.text('Corrige el dibujo: se cruza'), findsOneWidget);

      geofences.failure = null;
      await tester.tap(find.text('Avisar al entrar'));
      await tester.tap(find.text('Avisar al salir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('Sin avisos'), findsOneWidget);
      final saved = geofences.items.single;
      expect((saved.alertOnEnter, saved.alertOnExit), (false, false));
    });

    testWidgets('desactivar pregunta; reactivar no', (tester) async {
      await geofences.create(
        name: 'Bodega',
        boundary: const [LatLng(-33.4, -70.6), LatLng(-33.4, -70.5), LatLng(-33.5, -70.5)],
        alertOnEnter: true,
        alertOnExit: false,
      );
      await openList(tester);
      expect(find.text('Avisa al entrar'), findsOneWidget);
      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(geofences.items.single.active, isTrue);

      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Desactivar'));
      await tester.pumpAndSettle();
      expect(find.text('Desactivada'), findsOneWidget);
      expect(geofences.items.single.active, isFalse);

      await tester.tap(find.text('Reactivar'));
      await tester.pumpAndSettle();
      expect(geofences.items.single.active, isTrue);
    });

    testWidgets('editar no reactiva la que otra persona desactivó', (tester) async {
      await geofences.create(
        name: 'Bodega',
        boundary: const [LatLng(-33.4, -70.6), LatLng(-33.4, -70.5), LatLng(-33.5, -70.5)],
        alertOnEnter: true,
        alertOnExit: true,
      );
      await openList(tester);
      await tester.tap(find.text('Bodega'));
      await tester.pumpAndSettle();
      await geofences.deactivate(geofences.items.single.id);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tapSave(tester, 'Bodega norte');
      expect(find.text('Bodega norte'), findsOneWidget);
      expect(find.text('Desactivada'), findsOneWidget);
      expect(geofences.items.single.active, isFalse);
    });

    testWidgets('mientras guarda, el formulario no se cierra', (tester) async {
      await openList(tester);
      await tester.tap(find.byTooltip('Nueva geocerca'));
      await tester.pumpAndSettle();
      await draw(tester);

      final form = find.byType(TextFormField);
      Future<void> tapOutside() async {
        await tester.tapAt(const Offset(200, 20));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      // Sin guardar, un toque fuera lo cierra.
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tapOutside();
      expect(form, findsNothing);

      final hold = geofences.holdCreate = Completer<void>();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tester.enterText(form, 'Bodega');
      await tester.tap(find.text('Guardar'));
      await tester.pump();
      await tester.fling(find.text('Avisar al entrar'), const Offset(0, 400), 2000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Avisar al entrar').hitTestable(), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tapOutside();
      expect(form, findsOneWidget);

      hold.complete();
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      expect(find.byTooltip('Nueva geocerca'), findsOneWidget);
      expect(geofences.items, hasLength(1));
    });

    testWidgets('si se pierde la respuesta, reintentar no la duplica y cierra', (tester) async {
      geofences.loseResponse = true;
      await openList(tester);
      await tester.tap(find.byTooltip('Nueva geocerca'));
      await tester.pumpAndSettle();
      await draw(tester);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tapSave(tester, 'Bodega');
      expect(find.text(noConnection.message), findsOneWidget);
      expect(geofences.items, hasLength(1));

      // Cerrar el formulario para mirar el dibujo no hace olvidar el intento.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tapSave(tester, 'Bodega norte');
      expect(question, findsNothing);
      expect(find.byTooltip('Nueva geocerca'), findsOneWidget);
      expect(find.text('Bodega norte'), findsOneWidget);
      expect(geofences.items, hasLength(1));
    });
  });

  testWidgets('el título del historial se queda en 500 posiciones', (tester) async {
    session.isLoggedIn = true;
    vehicles.onHistory = () async => [positionAt(0)];
    await pumpApp(tester);
    await tester.tap(find.text('Vehículos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AAAA11'));
    await tester.pumpAndSettle();
    expect(find.text('Historial: última posición'), findsOneWidget);

    vehicles.onHistory = () async => [for (var m = 0; m > -500; m--) positionAt(m)];
    await tester.tap(find.byTooltip('Actualizar historial'));
    await tester.pumpAndSettle();
    vehicles.live.add((vehicleId: 1, position: positionAt(1)));
    await tester.pumpAndSettle();
    expect(find.text('Historial: últimas 500 posiciones'), findsOneWidget);
  });

  testWidgets('mientras reconoce todas, el botón espera', (tester) async {
    session.isLoggedIn = true;
    alerts.holdAcknowledge = Completer();
    await pumpApp(tester);
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    bool enabled() => tester
        .widget<TextButton>(
          find.ancestor(
            of: find.text('Reconocer todas'),
            matching: find.byWidgetPredicate((w) => w is TextButton),
          ),
        )
        .enabled;
    await tester.tap(find.text('Reconocer todas'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reconocer'));
    await tester.pumpAndSettle();
    expect(enabled(), isFalse);
    alerts.onList = (_) async => [];
    alerts.holdAcknowledge!.complete();
    await tester.pumpAndSettle();
    expect(find.text('No hay alertas pendientes.'), findsOneWidget);
    expect(find.text('2 alertas reconocidas'), findsOneWidget);
  });

  testWidgets('si falla reconocer todas, se avisa y siguen pendientes', (tester) async {
    session.isLoggedIn = true;
    alerts.failure = const ApiException('No se pudo reconocer');
    await pumpApp(tester);
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reconocer todas'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reconocer'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(SnackBar, 'No se pudo reconocer'), findsOneWidget);
    expect(find.text('Reconocer'), findsNWidgets(2));
    final button = find.ancestor(
      of: find.text('Reconocer todas'),
      matching: find.byWidgetPredicate((w) => w is TextButton),
    );
    expect(tester.widget<TextButton>(button).enabled, isTrue);
  });

  group('clave GPS nueva', () {
    Future<void> openForm(WidgetTester tester) async {
      session.isLoggedIn = true;
      await pumpApp(tester);
      await tester.tap(find.text('Vehículos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AAAA11'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Editar'));
      await tester.pumpAndSettle();
    }

    Future<void> accept(WidgetTester tester) async {
      await tester.tap(find.text('Generar clave nueva'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Generar'));
    }

    testWidgets('se muestra una vez y el formulario conserva lo escrito', (tester) async {
      await openForm(tester);
      await tester.enterText(find.byType(TextFormField).at(1), 'Camión 2');
      await accept(tester);
      await tester.pumpAndSettle();
      expect(find.text('clave-nueva'), findsOneWidget);
      expect(find.text('Copiar'), findsOneWidget);

      await tester.tap(find.text('Ya la guardé'));
      await tester.pumpAndSettle();
      expect(find.text('clave-nueva'), findsNothing);
      expect(find.text('Editar vehículo'), findsOneWidget);
      expect(find.text('Camión 2'), findsOneWidget);

      // Lo escrito no se guardó.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Camión 1'), findsOneWidget);
    });

    testWidgets('cancelar no llama al servidor', (tester) async {
      vehicles.onRegenerateKey = (_) => fail('no debía llamar');
      await openForm(tester);
      await tester.tap(find.text('Generar clave nueva'));
      await tester.pumpAndSettle();
      expect(find.textContaining('deja de funcionar al instante'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Editar vehículo'), findsOneWidget);
    });

    testWidgets('volver atrás mientras se genera no la pierde', (tester) async {
      final slow = Completer<VehicleWithKey>();
      vehicles.onRegenerateKey = (_) => slow.future;
      await openForm(tester);
      await accept(tester);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.binding.handlePopRoute();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      slow.complete((vehicle: vehicle(1, 'AAAA11'), deviceKey: 'clave-nueva'));
      await tester.pumpAndSettle();
      expect(find.text('clave-nueva'), findsOneWidget);
    });

    testWidgets('sin respuesta, avisa que la anterior puede no servir', (tester) async {
      vehicles.onRegenerateKey = (_) async => throw const ApiException('No se pudo conectar');
      await openForm(tester);
      await accept(tester);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'No se recibió la clave nueva. La anterior puede haber dejado de funcionar: genera otra.',
        ),
        findsOneWidget,
      );
      expect(find.text('No se pudo conectar'), findsNothing);

      vehicles.onRegenerateKey = (_) async =>
          throw const ApiException('El servidor respondió con un error (500).', status: 500);
      await accept(tester);
      await tester.pumpAndSettle();
      expect(find.text('El servidor respondió con un error (500).'), findsOneWidget);
      expect(find.text('Clave del GPS'), findsNothing);
    });

    testWidgets('al crear un vehículo no se ofrece', (tester) async {
      session.isLoggedIn = true;
      await pumpApp(tester);
      await tester.tap(find.text('Vehículos'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Nuevo vehículo'));
      await tester.pumpAndSettle();
      expect(find.text('Generar clave nueva'), findsNothing);
    });
  });

  group('viajes', () {
    // En hora local, como los muestra la app. El reloj de los tests marca el 23 de diciembre.
    DateTime at(int day, int hour, int minute) => DateTime(2026, 12, day, hour, minute);
    Trip trip(DateTime start, DateTime end, double km) =>
        Trip(start: start, end: end, distanceKm: km, maxSpeedKmh: 58);

    Future<void> openTrips(WidgetTester tester) async {
      session.isLoggedIn = true;
      now = DateTime(2026, 12, 23, 15);
      await pumpApp(tester);
      await tester.tap(find.text('Vehículos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AAAA11'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Viajes'));
      await tester.pumpAndSettle();
    }

    bool enabled(WidgetTester tester, String tooltip) =>
        tester
            .widget<IconButton>(
              find.ancestor(of: find.byTooltip(tooltip), matching: find.byType(IconButton)),
            )
            .onPressed !=
        null;

    testWidgets('muestra el total y las filas del día en orden', (tester) async {
      vehicles.onTrips = (from, to) async {
        expect(from, DateTime(2026, 12, 23));
        return [
          trip(at(23, 8, 10), at(23, 8, 52), 14.1),
          Stop(start: at(23, 8, 52), end: at(23, 10, 42)),
          trip(at(23, 10, 42), at(23, 11, 27), 16.8),
        ];
      };
      await openTrips(tester);
      expect(find.text('Viajes de AAAA11'), findsOneWidget);
      expect(find.text('Hoy'), findsOneWidget);
      expect(find.text('30,9 km · 2 viajes'), findsOneWidget);
      expect(find.text('14,1 km · máx. 58 km/h'), findsOneWidget);
      expect(find.text('Parada de 1 h 50 min'), findsOneWidget);
      final tops = [
        for (final range in ['8:10 – 8:52', '8:52 – 10:42', '10:42 – 11:27'])
          tester.getTopLeft(find.text(range)).dy,
      ];
      expect(tops, [...tops]..sort());
    });

    testWidgets('un vehículo desactivado también tiene viajes', (tester) async {
      vehicles.onList = () async => [vehicle(1, 'AAAA11').copyWith(active: false)];
      vehicles.onTrips = (_, _) async => [trip(at(23, 8, 10), at(23, 8, 52), 14.1)];
      await openTrips(tester);
      expect(find.text('14,1 km · 1 viaje'), findsOneWidget);
    });

    testWidgets('sin movimiento lo dice y permite actualizar', (tester) async {
      await openTrips(tester);
      expect(find.text('Sin viajes ni paradas este día.'), findsOneWidget);
      expect(find.text('Actualizar'), findsOneWidget);
    });

    testWidgets('se elige entre hoy y los 29 días anteriores', (tester) async {
      final asked = <DateTime>[];
      vehicles.onTrips = (from, _) async {
        asked.add(from);
        return [];
      };
      await openTrips(tester);
      expect((enabled(tester, 'Día anterior'), enabled(tester, 'Día siguiente')), (true, false));

      await tester.tap(find.byTooltip('Día anterior'));
      await tester.pumpAndSettle();
      expect(find.text('Ayer'), findsOneWidget);
      expect(enabled(tester, 'Día siguiente'), isTrue);

      await tester.tap(find.text('Ayer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('10'));
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      expect(asked.last, DateTime(2026, 12, 10));

      for (var i = 0; i < 16; i++) {
        await tester.tap(find.byTooltip('Día anterior'));
        await tester.pumpAndSettle();
      }
      expect(asked.last, DateTime(2026, 11, 24));
      expect(enabled(tester, 'Día anterior'), isFalse);
    });

    testWidgets('al pasar la medianoche, el día abierto pasa a ser ayer', (tester) async {
      final asked = <DateTime>[];
      vehicles.onTrips = (from, _) async {
        asked.add(from);
        return [];
      };
      await openTrips(tester);
      now = DateTime(2026, 12, 24, 8);
      await tester.pump(const Duration(seconds: 31));
      expect(find.text('Ayer'), findsOneWidget);

      await tester.tap(find.byTooltip('Día siguiente'));
      await tester.pumpAndSettle();
      expect(find.text('Hoy'), findsOneWidget);
      expect(asked.last, DateTime(2026, 12, 24));
    });

    testWidgets('una respuesta tardía de otro día no se muestra', (tester) async {
      final slow = Completer<List<TripEvent>>();
      vehicles.onTrips = (from, _) => switch (from.day) {
        22 => slow.future,
        21 => Future.value([trip(at(21, 9, 0), at(21, 9, 30), 5)]),
        _ => Future.value([]),
      };
      await openTrips(tester);
      await tester.tap(find.byTooltip('Día anterior'));
      await tester.pump();
      await tester.tap(find.byTooltip('Día anterior'));
      await tester.pumpAndSettle();
      slow.complete([trip(at(22, 7, 0), at(22, 7, 30), 9)]);
      await tester.pumpAndSettle();
      expect(find.text('9:00 – 9:30'), findsOneWidget);
      expect(find.text('7:00 – 7:30'), findsNothing);
    });

    testWidgets('un error no deja a la vista los viajes de otro día', (tester) async {
      vehicles.onTrips = (from, _) async => from.day == 23
          ? [trip(at(23, 8, 10), at(23, 8, 52), 14.1)]
          : throw const ApiException('El servidor respondió con un error (500).', status: 500);
      await openTrips(tester);
      await tester.tap(find.byTooltip('Día anterior'));
      await tester.pumpAndSettle();
      expect(find.text('Ayer'), findsOneWidget);
      expect(find.text('El servidor respondió con un error (500).'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.text('8:10 – 8:52'), findsNothing);
    });

    testWidgets('si falla al actualizar, los viajes siguen con el error encima', (tester) async {
      vehicles.onTrips = (_, _) async => [trip(at(23, 8, 10), at(23, 8, 52), 14.1)];
      await openTrips(tester);
      vehicles.onTrips = (_, _) async => throw const ApiException('Sin conexión');
      await tester.fling(find.text('8:10 – 8:52'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(find.text('8:10 – 8:52'), findsOneWidget);
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });

    VehiclePosition pointAt(DateTime time, double lat) => VehiclePosition(
      point: positionAt(0, lat: lat).point,
      recordedAt: time,
      speedKmh: 50,
      heading: 90,
    );

    testWidgets('tocar un viaje muestra su recorrido y al volver no recarga', (tester) async {
      var loads = 0;
      vehicles.onTrips = (from, _) async {
        loads++;
        return [
          trip(at(from.day, 8, 10), at(from.day, 8, 52), 14.1),
          Stop(start: at(from.day, 8, 52), end: at(from.day, 9, 20)),
        ];
      };
      vehicles.onRoute = () async => [
        pointAt(at(22, 8, 52), -33.41),
        pointAt(at(22, 8, 10), -33.45),
      ];
      await openTrips(tester);
      await tester.tap(find.byTooltip('Día anterior'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('8:52 – 9:20')); // Una parada no abre nada.
      await tester.pumpAndSettle();
      expect(find.text('Recorrido'), findsNothing);

      await tester.tap(find.text('8:10 – 8:52'));
      await tester.pumpAndSettle();
      expect(find.text('Recorrido'), findsOneWidget);
      expect(find.text('8:10 – 8:52'), findsOneWidget);
      expect(find.text('14,1 km · máx. 58 km/h'), findsOneWidget);
      expect(find.bySemanticsLabel('Salida'), findsOneWidget);
      expect(find.bySemanticsLabel('Llegada'), findsOneWidget);
      expect(find.textContaining('Recorrido parcial'), findsNothing);
      // La salida está al sur de la llegada.
      expect(
        tester.getCenter(find.text('Salida')).dy,
        greaterThan(tester.getCenter(find.text('Llegada')).dy),
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Ayer'), findsOneWidget);
      expect(find.text('8:10 – 8:52'), findsOneWidget);
      expect(loads, 2); // Hoy y ayer, una vez cada uno.

      // Si la sesión termina con el recorrido abierto, se va al inicio de sesión.
      await tester.tap(find.text('8:10 – 8:52'));
      await tester.pumpAndSettle();
      session.set(loggedIn: false);
      await tester.pumpAndSettle();
      expect(find.text('Iniciar sesión'), findsOneWidget);
    });

    testWidgets('el recorrido avisa si falta el comienzo, falla o ya no existe', (tester) async {
      vehicles.onTrips = (_, _) async => [trip(at(23, 0, 0), at(23, 15, 0), 420)];
      final slow = Completer<List<VehiclePosition>>();
      vehicles.onRoute = () => slow.future;
      await openTrips(tester);
      await tester.tap(find.text('0:00 – 15:00'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(FlutterMap), findsNothing);

      slow.completeError(const ApiException('Sin conexión'));
      await tester.pumpAndSettle();
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.text('0:00 – 15:00'), findsOneWidget);
      expect(find.byType(FlutterMap), findsNothing);

      vehicles.onRoute = () async => [];
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Ya no hay posiciones de este viaje.'), findsOneWidget);

      vehicles.onRoute = () async => [
        pointAt(at(23, 15, 0), -33.41),
        pointAt(at(23, 12, 13), -33.45),
      ];
      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();
      expect(find.text('Recorrido parcial: desde las 12:13'), findsOneWidget);
      expect(find.text('Llegada'), findsOneWidget);
      expect(find.text('Salida'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      vehicles.onRoute = () async => [
        pointAt(at(23, 15, 0), -33.41),
        pointAt(at(23, 1, 5), -33.45),
      ];
      await tester.tap(find.text('0:00 – 15:00'));
      await tester.pumpAndSettle();
      expect(find.text('Recorrido parcial: desde la 1:05'), findsOneWidget);
    });

    group('paso a paso', () {
      final forward = find.byTooltip('Adelantar 1 minuto');
      final back = find.byTooltip('Retroceder 1 minuto');
      MapCamera camera(WidgetTester tester) =>
          MapCamera.of(tester.element(find.byType(MarkerLayer).first));
      // Por encima de la línea completa, la del tramo hecho.
      int donePoints(WidgetTester tester) => tester
          .widgetList<PolylineLayer>(find.byType(PolylineLayer))
          .last
          .polylines
          .single
          .points
          .length;
      bool enabled(WidgetTester tester, Finder button) =>
          tester
              .widget<IconButton>(find.ancestor(of: button, matching: find.byType(IconButton)))
              .onPressed !=
          null;

      Future<void> openRoute(WidgetTester tester, List<VehiclePosition> newestFirst) async {
        vehicles.onTrips = (_, _) async => [trip(at(23, 8, 10), at(23, 8, 13), 3)];
        vehicles.onRoute = () async => newestFirst;
        await openTrips(tester);
        await tester.tap(find.text('8:10 – 8:13'));
        await tester.pumpAndSettle();
      }

      final route = [
        for (final (minute, lat) in [(13, -33.41), (12, -33.42), (11, -33.43)])
          pointAt(at(23, 8, minute), lat),
        VehiclePosition(point: positionAt(0, lat: -33.45).point, recordedAt: at(23, 8, 10)),
      ];

      testWidgets('los botones mueven el vehículo, sin pedir nada más', (tester) async {
        await openRoute(tester, route);
        vehicles.onRoute = () => fail('No debe volver a pedir el recorrido');
        final vehicleDisc = find.bySemanticsLabel('Vehículo');
        expect(find.text('8:10'), findsOneWidget);
        expect(find.text('Sin velocidad'), findsOneWidget);
        expect((enabled(tester, back), enabled(tester, forward)), (false, true));
        expect(donePoints(tester), 1);
        final start = tester.getCenter(vehicleDisc);
        final center = camera(tester).center;

        await tester.tap(forward);
        await tester.pumpAndSettle();
        expect(find.text('8:11'), findsOneWidget);
        expect(find.text('50 km/h'), findsOneWidget);
        expect(tester.widget<Slider>(find.byType(Slider)).value, 1);
        expect(donePoints(tester), 2);
        expect(tester.getCenter(vehicleDisc).dy, lessThan(start.dy)); // Va hacia el norte.
        expect(camera(tester).center, center); // Todo el recorrido está a la vista.

        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(find.text('8:10'), findsOneWidget);
        expect(tester.getCenter(vehicleDisc), start);
      });

      testWidgets('el deslizador llega al final y lee la hora', (tester) async {
        final semantics = tester.ensureSemantics();
        await openRoute(tester, route);
        expect(find.semantics.byValue('8:10'), findsOne);
        await tester.drag(find.byType(Slider), const Offset(800, 0));
        await tester.pumpAndSettle();
        expect(find.text('8:13'), findsOneWidget);
        expect(find.semantics.byValue('8:13'), findsOne);
        expect((enabled(tester, back), enabled(tester, forward)), (true, false));
        expect(donePoints(tester), 4);
        semantics.dispose();
      });

      testWidgets('con el mapa acercado, sigue al vehículo sin cambiar el zoom', (tester) async {
        await openRoute(tester, route);
        final map = tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!;
        map.move(route.last.point, 17);
        await tester.pumpAndSettle();
        await tester.tap(forward);
        await tester.pumpAndSettle();
        expect(camera(tester).zoom, 17);
        expect(camera(tester).center.latitude, closeTo(-33.43, 1e-6));
      });

      testWidgets('empieza donde empieza un recorrido parcial', (tester) async {
        await openRoute(tester, route.take(2).toList());
        expect(find.text('Recorrido parcial: desde las 8:12'), findsOneWidget);
        expect(find.text('8:12'), findsOneWidget);
        expect(enabled(tester, back), isFalse);
      });

      testWidgets('con una sola posición no hay controles', (tester) async {
        await openRoute(tester, [route.last]);
        expect(find.text('8:10'), findsOneWidget);
        expect(find.bySemanticsLabel('Vehículo'), findsOneWidget);
        expect(find.byType(Slider), findsNothing);
        expect(forward, findsNothing);
      });

      testWidgets('con un error no hay controles', (tester) async {
        await openRoute(tester, []);
        vehicles.onRoute = () async => throw const ApiException('Sin conexión');
        await tester.tap(find.text('Actualizar'));
        await tester.pumpAndSettle();
        expect(find.text('Sin conexión'), findsOneWidget);
        expect(find.byType(Slider), findsNothing);
        expect(forward, findsNothing);
      });
    });
  });

  group('clave propia', () {
    const notice = 'Clave cambiada. Entra con la nueva.';
    const next = 'una clave larga';

    Future<void> fill(WidgetTester tester, {String repeated = next}) async {
      session.isLoggedIn = true;
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Cuenta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cambiar clave'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'actual');
      await tester.enterText(find.byType(TextFormField).at(1), next);
      await tester.enterText(find.byType(TextFormField).at(2), repeated);
      await tester.tap(find.text('Guardar'));
    }

    testWidgets('al cambiarla se vuelve a entrar con la nueva', (tester) async {
      await fill(tester);
      await tester.pumpAndSettle();
      expect(auth.changes, [('actual', next)]);
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.text(notice), findsOneWidget);
    });

    testWidgets('avisa igual si la sesión se cierra antes de la respuesta', (tester) async {
      auth.holdChange = Completer();
      await fill(tester);
      await tester.pump();
      session.set(loggedIn: false);
      await tester.pumpAndSettle();
      expect(find.text('Iniciar sesión'), findsOneWidget);
      auth.holdChange!.complete();
      await tester.pumpAndSettle();
      expect(find.text(notice), findsOneWidget);
    });

    testWidgets('si las nuevas no coinciden, no se envía', (tester) async {
      await fill(tester, repeated: 'otra clave larga');
      await tester.pumpAndSettle();
      expect(find.text('Las claves no coinciden'), findsOneWidget);
      expect(auth.changes, isEmpty);
    });

    for (final (name, failure, message) in [
      (
        'la actual está mal',
        const ApiException('Revisa', fieldErrors: {'currentPassword': 'no es tu clave actual'}),
        'no es tu clave actual',
      ),
      (
        'hubo muchos intentos',
        const ApiException('Demasiados intentos fallidos: espera 15 minutos', status: 429),
        'Demasiados intentos fallidos: espera 15 minutos',
      ),
      ('no hay conexión', noConnection, noConnection.message),
    ]) {
      testWidgets('si $name, lo dice y la sesión sigue', (tester) async {
        auth.failure = failure;
        await fill(tester);
        await tester.pumpAndSettle();
        expect(find.text(message), findsOneWidget);
        expect(find.text('Clave actual'), findsOneWidget);
        expect(session.isLoggedIn, isTrue);
      });
    }
  });

  group('usuarios', () {
    Future<void> openList(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      session.isLoggedIn = true;
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Cuenta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usuarios'));
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openNew(WidgetTester tester) async {
      await openList(tester);
      await tap(tester, find.byTooltip('Nuevo usuario'));
      await tester.enterText(find.byType(TextFormField).at(0), 'ana@ejemplo.cl');
      await tester.enterText(find.byType(TextFormField).at(1), 'Ana Pérez');
      await tester.enterText(find.byType(TextFormField).at(2), 'una clave larga');
    }

    Future<void> chooseVehicle(WidgetTester tester, String label) async {
      await tap(tester, find.byType(DropdownButtonFormField<int?>));
      await tap(tester, find.text(label).last);
    }

    testWidgets('la lista muestra rol y vehículo, y vuelve al mapa', (tester) async {
      users.items = [
        driver(5, 'Ana Pérez', vehicleId: 1),
        driver(6, 'Bruno Soto'),
        driver(7, 'Carla Díaz', active: false),
        driver(8, 'Diego Paz', vehicleId: 77),
      ];
      await openList(tester);
      expect(find.text('persona5@ejemplo.cl'), findsOneWidget);
      expect(find.text('Conductor · AAAA11'), findsOneWidget);
      expect(find.text('Conductor · Sin vehículo'), findsOneWidget);
      expect(find.text('Conductor · Sin vehículo · Desactivado'), findsOneWidget);
      // Tiene un vehículo que la app no conoce: no se dice que no tiene.
      expect(find.text('Conductor'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('sin conexión lo dice y deja reintentar', (tester) async {
      users.failure = noConnection;
      await openList(tester);
      expect(find.text(noConnection.message), findsOneWidget);
      users
        ..failure = null
        ..items = [driver(5, 'Ana Pérez')];
      await tap(tester, find.text('Reintentar'));
      expect(find.text('Ana Pérez'), findsOneWidget);
    });

    testWidgets('crear un conductor con vehículo; un error conserva lo escrito', (tester) async {
      vehicles.onList = () async => [
        vehicle(1, 'AAAA11'),
        vehicle(2, 'BBBB22').copyWith(active: false),
      ];
      await openNew(tester);
      await tap(tester, find.byType(DropdownButtonFormField<int?>));
      expect(find.textContaining('BBBB22'), findsNothing);
      await tap(tester, find.text('AAAA11 · Camión 1').last);

      await tester.enterText(find.byType(TextFormField).at(2), 'a' * 11);
      await tap(tester, find.text('Guardar'));
      expect(find.text('Usa al menos 12 caracteres'), findsOneWidget);
      expect(users.items, isEmpty);
      await tester.enterText(find.byType(TextFormField).at(2), 'una clave larga');

      for (final failure in [
        const ApiException('Ya existe un usuario', status: 409),
        noConnection,
      ]) {
        users.failure = failure;
        await tap(tester, find.text('Guardar'));
        expect(find.text(failure.message), findsOneWidget);
        expect(find.text('Ana Pérez'), findsOneWidget);
      }

      users.failure = null;
      await tap(tester, find.text('Guardar'));
      expect(find.text('Conductor · AAAA11'), findsOneWidget);
      expect(users.passwords.values, ['una clave larga']);
    });

    testWidgets('un administrador se guarda sin vehículo aunque se hubiera elegido', (
      tester,
    ) async {
      await openNew(tester);
      await chooseVehicle(tester, 'AAAA11 · Camión 1');
      await tap(tester, find.text('Administrador'));
      expect(find.byType(DropdownButtonFormField<int?>), findsNothing);
      await tap(tester, find.text('Guardar'));
      expect((users.items.single.isAdmin, users.items.single.vehicleId), (true, null));
    });

    testWidgets('editar cambia el vehículo, sin reactivar lo que otra persona desactivó', (
      tester,
    ) async {
      vehicles.onList = () async => [vehicle(1, 'AAAA11'), vehicle(2, 'BBBB22')];
      users.items = [driver(5, 'Ana Pérez', vehicleId: 1)];
      await openList(tester);
      await tap(tester, find.text('Ana Pérez'));
      expect(find.text('persona5@ejemplo.cl'), findsOneWidget);
      await chooseVehicle(tester, 'BBBB22 · Camión 2');
      users.items = [driver(5, 'Ana Pérez', vehicleId: 1, active: false)];
      await tap(tester, find.text('Guardar'));
      expect(users.items, [driver(5, 'Ana Pérez', vehicleId: 2, active: false)]);
      expect(find.text('Conductor · BBBB22 · Desactivado'), findsOneWidget);
    });

    for (final (name, load) in [
      ('está desactivado', () async => [vehicle(1, 'AAAA11').copyWith(active: false)]),
      ('no se pudo cargar', () async => throw noConnection),
    ]) {
      testWidgets('editar conserva el vehículo asignado si $name', (tester) async {
        vehicles.onList = load;
        users.items = [driver(5, 'Ana Pérez', vehicleId: 1)];
        await openList(tester);
        await tap(tester, find.text('Ana Pérez'));
        await tester.enterText(find.byType(TextFormField).at(1), 'Ana P.');
        await tap(tester, find.text('Guardar'));
        expect(users.items, [driver(5, 'Ana P.', vehicleId: 1)]);
      });
    }

    testWidgets('quitarse el rol propio muestra el mensaje del servidor', (tester) async {
      users.items = [driver(5, 'Ana Pérez')];
      await openList(tester);
      await tap(tester, find.text('Ana Pérez'));
      users.failure = const ApiException('No puedes quitarte el rol', status: 409);
      await tap(tester, find.text('Guardar'));
      expect(find.text('No puedes quitarte el rol'), findsOneWidget);
    });

    testWidgets('abrir la edición sin pasar por la lista no crea otro usuario', (tester) async {
      session.isLoggedIn = true;
      users.items = [driver(5, 'Ana Pérez')];
      await pumpApp(tester);
      final router = GoRouter.of(tester.element(find.byType(NavigationBar)))..go('/users/5/edit');
      await tester.pumpAndSettle();
      expect(find.text('Ana Pérez'), findsOneWidget);
      router.go('/users/404/edit');
      await tester.pumpAndSettle();
      expect(find.text('No existe ese usuario.'), findsOneWidget);
    });

    testWidgets('desactivar pregunta; reactivar no', (tester) async {
      users.items = [driver(5, 'Ana Pérez', vehicleId: 1)];
      await openList(tester);
      await tap(tester, find.text('Desactivar'));
      expect(find.text('Desactivar a Ana Pérez'), findsOneWidget);
      await tap(tester, find.text('Cancelar'));
      expect(users.items.single.active, isTrue);

      await tap(tester, find.text('Desactivar'));
      await tap(tester, find.widgetWithText(FilledButton, 'Desactivar'));
      expect(users.items, [driver(5, 'Ana Pérez', vehicleId: 1, active: false)]);
      await tap(tester, find.text('Reactivar'));
      expect(users.items, [driver(5, 'Ana Pérez', vehicleId: 1)]);
    });

    testWidgets('restablecer una clave: tras un error se puede reintentar', (tester) async {
      users.items = [driver(5, 'Ana Pérez')];
      await openList(tester);
      await tap(tester, find.text('Ana Pérez'));
      await tap(tester, find.text('Restablecer clave'));
      final field = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(field, 'una clave larga');
      users.failure = const ApiException('El servidor respondió con un error (500).', status: 500);
      await tap(tester, find.text('Restablecer'));
      expect(find.text('El servidor respondió con un error (500).'), findsOneWidget);
      expect(users.passwords, isEmpty);

      users.failure = null;
      await tap(tester, find.text('Restablecer'));
      expect(users.passwords, {5: 'una clave larga'});
      expect(find.text('Clave cambiada. Entrégasela a Ana Pérez.'), findsOneWidget);
    });
  });
}
