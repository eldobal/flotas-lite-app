# Tasks

## 1. Alerta sin señal

- [x] 1.1 Agregar `AlertType.noSignal` y traducir `NO_SIGNAL` en `AlertModel`; verificar en `test/models_test.dart` que `NO_SIGNAL` se reconoce y que un tipo inventado sigue siendo `unknown`
- [x] 1.2 Mostrar el ícono propio en la lista y sumar una alerta sin señal a `lib/previews.dart`; verificar en `test/app_test.dart` que una alerta en vivo de ese tipo aparece con su ícono, sube el contador y se puede reconocer, y que `test/previews_test.dart` pasa

## 2. Límite de velocidad

- [x] 2.1 Crear `validateSpeedLimit` en `core/validators.dart` y usarlo en el formulario; verificar en `test/models_test.dart` los valores vacío, 0, 80,5, 400 y 400,5
- [x] 2.2 Verificar en `test/app_test.dart` que guardar con 400,5 muestra "Máximo 400 km/h" y no envía nada, al crear y al editar

## 3. Integración

- [x] 3.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 3.2 En el simulador, con una copia aislada del backend, dejar un vehículo de prueba más de 5 minutos sin lecturas y comprobar que llega la alerta con su ícono; revisar la lista en claro, oscuro y con letra grande
