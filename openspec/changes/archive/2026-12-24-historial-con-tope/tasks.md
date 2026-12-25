# Tasks

## 1. Implementación

- [x] 1.1 Cortar el historial a 500 en `HistoryCubit`; verificar en `test/cubits_test.dart` 500 más 22 en vivo, 30 más 2, y las que llegan durante una carga de 500
- [x] 1.2 Verificar en `test/app_test.dart` el título con 1 posición y con más de 500

## 2. Integración

- [x] 2.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 2.2 En el simulador, con un vehículo en movimiento y más de 500 posiciones, comprobar que el título se queda en 500 y la línea sigue avanzando
