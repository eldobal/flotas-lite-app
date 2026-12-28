import 'package:flotas_lite_app/core/config.dart';
import 'package:flotas_lite_app/main.dart' as app;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sin sesión guardada, la app abre en el inicio de sesión', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await app.main();
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);
    // Los tests corren como Android: el equipo se alcanza desde el emulador por 10.0.2.2.
    expect(defaultTargetPlatform, TargetPlatform.android);
    expect((apiUrl, wsUrl), ('http://10.0.2.2:8080', 'ws://10.0.2.2:8080/ws'));
  });
}
