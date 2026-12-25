# Tasks

## 1. Datos

- [x] 1.1 Crear `Trip`, `Stop` y su traducción desde JSON, en una sola lista ordenada por inicio; verificar en `test/models_test.dart` con una respuesta de dos viajes y una parada, y con listas vacías
- [x] 1.2 Agregar `trips` al repositorio de vehículos y a sus versiones falsas en `test/fakes.dart` y `lib/previews.dart`; verificar con un test que envía `from` y `to` en UTC, con `Z`
- [x] 1.3 Agregar `formatKm` y `formatDuration`; verificar en `test/format_test.dart` 0 km, 14,1 km, 28 min, 1 h y 1 h 50 min

## 2. Pantalla

- [x] 2.1 Crear `TripsCubit` y el cálculo del rango del día; verificar en `test/cubits_test.dart` un día normal, y que el rango empieza y termina en medianoches locales consecutivas
- [x] 2.2 Crear la página con total, lista y estados de carga, vacío y error; verificar en `test/app_test.dart` los textos de la spec, el error al abrir y el error al actualizar
- [x] 2.3 Agregar el selector de día con flechas y calendario; verificar en `test/app_test.dart` los límites de hoy y 29 días, el calendario, y que una respuesta tardía de otro día no se muestra
- [x] 2.4 Agregar la ruta y el botón "Viajes" en el detalle; verificar en `test/app_test.dart` que se abre desde un vehículo activo y desde uno desactivado
- [x] 2.5 Agregar el preview "Viajes" a `lib/previews.dart`; verificar en `test/previews_test.dart` que la página y el detalle caben en claro, oscuro y con letra al 150 %

## 3. Integración

- [x] 3.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores; repetir los tests del rango con `TZ=America/Santiago` para cubrir el cambio de hora
- [x] 3.2 En el simulador, con una copia aislada del backend y un vehículo cuyas lecturas se envían por `POST /api/telemetry/batch`, comparar la pantalla con la respuesta del servidor para un día con viajes, una parada y un silencio
- [x] 3.3 Medir cuánto tarda el día completo de un vehículo con unas 39.000 posiciones y anotarlo en design.md
