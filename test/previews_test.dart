import 'package:flotas_lite_app/previews.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final screens = {
    'login': loginPreview,
    'mapa': mapPreview,
    'vehículos': vehiclesPreview,
    'detalle': vehicleDetailPreview,
    'formulario': vehicleFormPreview,
    'geocercas': geofencesPreview,
    'alertas': alertsPreview,
  };

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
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
    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
