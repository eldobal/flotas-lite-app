# Tasks

## 1. Paso por el recorrido

- [x] 1.1 Crear la función que calcula la posición al adelantar o retroceder 1 minuto; verificar en `test/cubits_test.dart` una posición cada 10 segundos en ambos sentidos, un hueco de 3 minutos, menos de un minuto para cada extremo y los dos extremos

## 2. Pantalla

- [x] 2.1 Separar el disco con el rumbo de `vehicleMarker` y permitir la línea atenuada en `RouteLine`; verificar que los tests del mapa y del detalle siguen pasando sin cambios
- [x] 2.2 Mostrar el vehículo, el tramo hecho, la hora y la velocidad; verificar en `test/app_test.dart` que abre en la primera posición, también en un recorrido parcial, y "Sin velocidad"
- [x] 2.3 Agregar los botones y el deslizador; verificar en `test/app_test.dart` adelantar, retroceder, arrastrar hasta el final, botones deshabilitados en los extremos, la hora en el lector de pantalla, que no se vuelve a pedir el recorrido, y que no hay controles con una sola posición, al cargar ni con error
- [x] 2.4 Seguir al vehículo si sale de la vista; verificar en `test/app_test.dart` que el mapa no se mueve con el recorrido completo a la vista y que con el mapa acercado se centra sin cambiar el zoom
- [x] 2.5 Dar al preview "Recorrido de un viaje" varias posiciones para que se vean los controles; verificar en `test/previews_test.dart` claro, oscuro y letra al 150 %

## 3. Integración

- [x] 3.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 3.2 En el simulador, recorrer un viaje real con los botones y el deslizador, con el mapa completo y acercado; repetir con uno de 5.000 posiciones y anotar si el arrastre es fluido. En el simulador, el arrastre funcionó con 88 y con 5.000 posiciones, sin medir cuadros por segundo. En una prueba de widgets en el Mac, en debug, cada movimiento con 5.000 tomó 6 ms de mediana y 8,5 ms en el percentil 90. Falta ver la fluidez en un teléfono real
