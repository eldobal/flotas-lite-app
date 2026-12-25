# Tasks

## 1. Datos

- [x] 1.1 Agregar `route` al repositorio de vehículos, con la paginación por cursor, y a sus versiones falsas en `test/fakes.dart` y `lib/previews.dart`; verificar con tests del repositorio: una página, tres páginas, dos posiciones con la misma hora en páginas distintas, tope de 10 con aviso, exactamente 5.000 sin aviso, y una falla en la segunda
- [x] 1.2 Crear `RouteCubit`; verificar en `test/cubits_test.dart` la carga, el reintento y que una posición en vivo no cambia el recorrido

## 2. Pantalla

- [x] 2.1 Crear la página con los datos del viaje, el mapa, "Salida", "Llegada" y el aviso de recorrido parcial; verificar en `test/app_test.dart` los textos, que las marcas se leen con lector de pantalla y que en un recorrido parcial no hay "Salida"
- [x] 2.2 Mostrar carga, error con "Reintentar" y viaje sin posiciones; verificar los tres en `test/app_test.dart`
- [x] 2.3 Abrir la página al tocar un viaje y volver a la misma fecha; verificar en `test/app_test.dart` que al volver no se recarga y que una parada no se puede tocar
- [x] 2.4 Agregar el preview "Recorrido de un viaje" a `lib/previews.dart`; verificar en `test/previews_test.dart` claro, oscuro y letra al 150 %

## 3. Integración

- [x] 3.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 3.2 En el simulador, con una copia aislada del backend, abrir un viaje de más de 500 posiciones y uno de más de 5.000; comparar la cantidad de peticiones y de puntos con la base, y anotar cuánto tarda cada uno

## Workflow follow-up

- Aplicar y archivar `viajes-y-paradas` antes de empezar este cambio.
