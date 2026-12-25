# Proposal

## Why

En el detalle, el mapa encuadra todo el recorrido y ahí se queda: con posiciones en vivo, el vehículo avanza y puede salirse de la vista.

## What Changes

- Al tocar el marcador del vehículo en el detalle, el mapa se acerca un nivel de zoom y lo centra, deslizándose en 500 ms.
- Desde ahí lo sigue con cada posición nueva.
- Deja de seguirlo en cuanto se arrastra o se hace zoom en el mapa a mano. Volver a tocar el marcador retoma el seguimiento.

Fuera de alcance: seguir sin tocar el marcador, un botón para dejar de seguir, cambiar el encuadre inicial y el mapa principal.

No necesita nada nuevo del backend: usa las posiciones en vivo que el detalle ya recibe.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `vehiculos`: se añade el requisito de seguir al vehículo en el detalle.

## Impact

`vehicle_detail_page.dart`, `map_page.dart` (el deslizado pasa a ser común), `core/widgets/app_map.dart`, `vehicles_page.dart` y `geofences_page.dart` (el `Hero` de sus botones flotantes chocaba al abrir el detalle) y `test/app_test.dart`. Sin dependencias nuevas. Parte del código de `centrar-vehiculo-seleccionado`, todavía sin archivar.
