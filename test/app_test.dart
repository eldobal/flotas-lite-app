import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flotas_lite_app/app.dart';
import 'package:flotas_lite_app/core/live/live_client.dart';
import 'package:flotas_lite_app/core/network/api_exception.dart';
import 'package:flotas_lite_app/core/router.dart';
import 'package:flotas_lite_app/core/session/session_manager.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert_repository.dart';
import 'package:flotas_lite_app/features/auth/domain/auth_repository.dart';
import 'package:flotas_lite_app/features/geofences/domain/geofence_repository.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'fakes.dart';

class MockLive extends Mock implements LiveClient {}

class FakeSession extends ChangeNotifier implements SessionManager {
  @override
  bool isLoggedIn = false;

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
}

void main() {
  late FakeSession session;
  late FakeVehicles vehicles;
  late FakeAlerts alerts;
  late MockLive live;

  setUp(() {
    session = FakeSession();
    vehicles = FakeVehicles()..onList = () async => [vehicle(1, 'AAAA11')];
    alerts = FakeAlerts()..onList = (_) async => [alert(1), alert(2)];
    live = MockLive();
    when(() => live.offline).thenReturn(ValueNotifier(false));
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<LiveClient>.value(value: live),
          RepositoryProvider<AuthRepository>(create: (_) => FakeAuth(session)),
          RepositoryProvider<VehicleRepository>.value(value: vehicles),
          RepositoryProvider<AlertRepository>.value(value: alerts),
          RepositoryProvider<GeofenceRepository>.value(value: FakeGeofences()),
        ],
        child: FlotasApp(router: createRouter(session)),
      ),
    );
    await tester.pumpAndSettle();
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

    await tester.tap(find.byTooltip('Cerrar sesión'));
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
}
