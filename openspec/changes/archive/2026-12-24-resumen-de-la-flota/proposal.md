# Proposal

## Why

El encabezado del mapa solo dice "Mapa", que la pantalla ya muestra. Con la flota en pantalla, la persona que mira el mapa podría saber de un vistazo cuántos vehículos se ven y cuántos llevan tiempo sin señal, sin tocar un marcador ni abrir la lista.

## What Changes

- El título "Mapa" del encabezado se reemplaza por un resumen con la forma "3 vehículos · 1 sin señal".
- Cuenta solo los vehículos que se ven en el mapa: activos y con posición.
- Si ninguno está sin señal, dice "3 vehículos · todos con señal", o "1 vehículo · con señal".
- Mientras la flota se carga, o si la carga falla, sigue diciendo "Mapa".
- Sin conexión en vivo, dice "1 sin datos" en lugar de "1 sin señal", con el mismo criterio que el resto de la app.
- El resumen se actualiza solo, con el reloj de la flota, igual que los avisos de sin señal.
- Sin cambios en el backend.

## Capabilities

### New Capabilities
- Ninguna.

### Modified Capabilities
- `mapa`: el encabezado muestra el resumen de la flota en lugar del título.

## Impact

- Dominio: conteo de vehículos mostrados y sin señal, en `lib/features/vehicles/domain/fleet_summary.dart`, sin widgets, para probarlo aparte.
- Presentación: `_MapHeader` en `map_page.dart`, que escucha el reloj y la conexión que ya existen en `FleetCubit`.
- Backend: ninguno.
- Tests: pruebas de dominio y del encabezado en `test/app_test.dart`.

## Fuera de alcance

- Contar vehículos activos sin ninguna posición: siguen apareciendo como "Sin posición" en la lista, pero no en el resumen del mapa.
- Filtrar el mapa o la lista desde el encabezado.
- Mostrar la hora de la última actualización o el número de alertas, que ya están en otras partes de la app.
