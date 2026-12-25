# Proposal

## Why

Al tocar un marcador, la hoja de resumen tapa la parte inferior del mapa: si el vehículo estaba ahí, deja de verse justo cuando se lo selecciona.

## What Changes

- Al tocar un marcador, el mapa centra ese vehículo en la zona que queda libre entre el título y la hoja de resumen, sin cambiar el zoom.
- El mapa se desliza hasta el vehículo en 500 ms en vez de saltar, tanto al centrarlo como al seguirlo.
- Mientras la hoja está abierta, el mapa sigue al vehículo con cada posición nueva. Al cerrarla deja de seguirlo y no vuelve atrás.

Fuera de alcance: seguirlo con la hoja cerrada, animar el zoom, animar "Ver toda la flota", cambiar el zoom, la pantalla de detalle y la lista de vehículos.

No necesita nada nuevo del backend: usa la posición que el mapa ya muestra.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `mapa`: se añade el requisito de seguir al vehículo seleccionado y "Encuadre de la flota" lo admite como excepción.

## Impact

`lib/features/vehicles/presentation/map_page.dart` y `test/app_test.dart`. Sin dependencias nuevas.
