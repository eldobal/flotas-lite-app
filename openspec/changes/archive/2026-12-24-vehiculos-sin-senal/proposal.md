# Proposal

## Why

Hoy, si el GPS de un vehículo deja de enviar posiciones, la app sigue mostrando su última velocidad, su marcador y su color como si fueran actuales, y la lista no dice desde cuándo. Quien sigue la flota puede tomar una decisión con un dato de horas atrás.

## What Changes

- Un vehículo activo se considera **sin señal** cuando su última posición tiene más de 5 minutos, medidos con la hora del teléfono.
- La lista de vehículos muestra "Sin señal hace" seguido del tiempo en lugar de la velocidad, y oculta la barra. El tiempo va en minutos hasta 59 min, en horas hasta 23 h, y en días desde 24 h.
- El marcador del mapa se ve gris y no rojo, aunque su última velocidad supere el límite.
- El resumen del mapa y el detalle muestran "Sin señal desde hace" con el mismo tiempo, en lugar de la velocidad, junto a la hora de la última posición.
- Sin conexión en vivo, el mismo aviso dice "Sin datos desde hace" con el mismo tiempo, porque la app no puede saber si el GPS sigue enviando.
- Las pantallas se actualizan solas al cumplirse el umbral, sin esperar una posición nueva.
- Sin cambios en el backend.

## Capabilities

### New Capabilities
- Ninguna.

### Modified Capabilities
- `vehiculos`: la lista de vehículos muestra el aviso de sin señal en lugar de la velocidad.
- `mapa`: el marcador sin señal se ve gris y no rojo, y el resumen muestra el aviso.

## Impact

- Dominio: la regla de sin señal, en `lib/features/vehicles/domain/vehicle.dart`, con el reloj recibido por parámetro.
- Presentación: `fleet_cubit.dart` (reloj que avanza cada 30 s), `vehicles_page.dart`, `vehicle_marker.dart`, `map_page.dart` (resumen, también usado por el detalle), `vehicle_detail_page.dart` (marcador) y `MapColors` en `app_map.dart`.
- Cableado: `home_shell.dart`, `router.dart` y `previews.dart` pasan el reloj y la conexión; el texto del aviso está en `core/format.dart`.
- Conexión: se usa `LiveClient.offline`, que ya existe.
- Backend: ninguno. La API ya entrega `lastPosition.recordedAt`, y el tema `/topic/fleet` también lo incluye.
- Tests: pruebas de dominio, del cubit y en `test/app_test.dart`.

## Fuera de alcance

- Alerta del servidor cuando un GPS calla: exigiría un tipo de alerta nuevo en el backend.
- Umbral configurable: queda fijo en 5 minutos.
- Vehículos sin ninguna posición, que siguen con "Sin posición", y vehículos desactivados, que ya se ven atenuados.
