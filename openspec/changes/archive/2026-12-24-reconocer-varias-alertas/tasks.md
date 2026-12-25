# Tasks

## 1. Datos

- [x] 1.1 Agregar `acknowledgeAll` al repositorio de alertas y a sus versiones falsas en `test/fakes.dart` y `lib/previews.dart`; verificar con un test que envía `{"ids": [...]}` a `POST /api/alerts/acknowledge` y traduce la respuesta
- [x] 1.2 Agregar `openIds` y `acknowledgeAll` a `AlertsCubit`; verificar en `test/cubits_test.dart` el tope de 500 más recientes, que una alerta llegada después sigue pendiente, y que si falla la recarga las reconocidas se conservan

## 2. Pantalla

- [x] 2.1 Agregar "Reconocer todas" con confirmación, bloqueo mientras espera y aviso de resultado; verificar en `test/app_test.dart` confirmar, cancelar, una alerta que llega con la confirmación abierta, error y una sola pendiente
- [x] 2.2 Verificar en `test/previews_test.dart` que la pantalla de alertas y la confirmación caben con letra al 150 %

## 3. Integración

- [x] 3.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 3.2 En el simulador, con una copia aislada del backend con más de 500 pendientes, reconocer todas y comprobar en la base que se marcaron exactamente las que mostraba la lista y que aparecen las siguientes
