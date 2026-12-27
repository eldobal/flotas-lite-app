import 'package:flotas_lite_app/previews.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final screens = {
    'login': loginPreview,
    'mapa': mapPreview,
    'vehículos': vehiclesPreview,
    'detalle': vehicleDetailPreview,
    'viajes': tripsPreview,
    'recorrido': routePreview,
    'formulario': vehicleFormPreview,
    'editar vehículo': vehicleEditPreview,
    'geocercas': geofencesPreview,
    'editor de geocerca': geofenceEditorPreview,
    'alertas': alertsPreview,
    'cambiar clave': changePasswordPreview,
    'usuarios': usersPreview,
    'nuevo usuario': userFormPreview,
    'editar usuario': userEditPreview,
    'mapa del conductor': driverMapPreview,
    'vehículos del conductor': driverVehiclesPreview,
    'detalle del conductor': driverDetailPreview,
    'alertas del conductor': driverAlertsPreview,
    'mapa sin vehículo': noVehicleMapPreview,
    'vehículos sin vehículo': noVehicleListPreview,
  };

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(previewApp(screen));
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    // Un desborde o una excepción al dibujar hacen fallar el test.
    testWidgets('$name se dibuja en claro, oscuro y con letra grande', (tester) async {
      await pump(tester, screen());
      await pump(tester, screen(), brightness: Brightness.dark);
      await pump(tester, screen(), textScale: 1.5);
    });
  }

  testWidgets('el diálogo de confirmación entra en la pantalla con letra grande', (tester) async {
    await pump(tester, vehiclesPreview(), textScale: 1.5);
    await tester.tap(find.byTooltip('Cuenta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('el resumen del mapa entra en la pantalla con letra grande', (tester) async {
    await pump(tester, mapPreview(), textScale: 1.5);
    await tester.tap(find.text('FGHJ45'));
    await tester.pumpAndSettle();
    expect(find.text('38 km/h (límite 60 km/h)'), findsOneWidget);
    expect(find.text('Ver detalle'), findsOneWidget);
  });

  testWidgets('el formulario de geocerca entra en la pantalla con letra grande', (tester) async {
    await pump(tester, geofenceEditorPreview(), textScale: 1.5);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('Avisar al salir'), findsOneWidget);
    expect(find.text('Guardar').hitTestable(), findsOneWidget);
  });

  testWidgets('el inicio de sesión se puede desplazar en un teléfono chico', (tester) async {
    await pump(tester, loginPreview(), textScale: 1.5, size: const Size(320, 568));
    await tester.scrollUntilVisible(
      find.text('Iniciar sesión'),
      100,
      // Los campos de texto también son desplazables: el primero es la pantalla.
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Iniciar sesión').hitTestable(), findsOneWidget);
  });

  testWidgets('reconocer todas entra en la pantalla con letra grande', (tester) async {
    await pump(tester, alertsPreview(), textScale: 1.5);
    await tester.tap(find.text('Reconocer todas'));
    await tester.pumpAndSettle();
    expect(find.text('Reconocer 3 alertas'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Reconocer').hitTestable(), findsOneWidget);
  });

  testWidgets('restablecer una clave entra en la pantalla con letra grande', (tester) async {
    await pump(tester, userEditPreview(), textScale: 1.5);
    await tester.ensureVisible(find.text('Restablecer clave'));
    await tester.tap(find.text('Restablecer clave'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Restablecer').hitTestable(), findsOneWidget);
  });

  testWidgets('generar una clave entra en la pantalla con letra grande', (tester) async {
    await pump(tester, vehicleEditPreview(), textScale: 1.5);
    await tester.tap(find.text('Generar clave nueva'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Generar').hitTestable(), findsOneWidget);
  });
}
