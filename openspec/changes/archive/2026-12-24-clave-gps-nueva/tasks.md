# Tasks

## 1. Datos

- [x] 1.1 Agregar `regenerateKey` al repositorio de vehículos y a sus versiones falsas en `test/fakes.dart` y `lib/previews.dart`; verificar con un test que llama a `POST /api/vehicles/{id}/device-key` y devuelve la clave
- [x] 1.2 Agregar `regenerateKey` a `FleetCubit`; verificar en `test/cubits_test.dart` que devuelve la clave, que la clave no queda en el estado y que la última posición se conserva

## 2. Formulario

- [x] 2.1 Agregar "Generar clave nueva" con confirmación, solo al editar, y abrir el diálogo de la clave sin salir del formulario; verificar en `test/app_test.dart` generar, cancelar, conservar lo escrito, volver atrás mientras espera y que no aparece al crear
- [x] 2.2 Mostrar el texto propio cuando no llega respuesta; verificar en `test/app_test.dart` el corte de conexión y un error 500
- [x] 2.3 Agregar el preview "Editar vehículo" a `lib/previews.dart`; verificar en `test/previews_test.dart` que el formulario y la confirmación caben con letra al 150 %

## 3. Integración

- [x] 3.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 3.2 En el simulador, con una copia aislada del backend y un vehículo de prueba, generar una clave y comprobar con `POST /api/telemetry` que la anterior recibe 401 y la nueva 201
