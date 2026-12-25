# Proposal

## Why

El detalle de un vehículo suma cada posición en vivo a la línea del mapa y nunca quita ninguna. Tras 8 horas abierto, con una posición cada 2 segundos, acumula 14.900 puntos que se vuelven a dibujar con cada lectura.

## What Changes

- El historial conserva las 500 posiciones más recientes: al llegar una nueva, sale la más antigua.
- El título deja de crecer: con más de 500 dice siempre "Historial: últimas 500 posiciones".
- La spec recoge también el texto con una sola posición, "Historial: última posición", que ya está corregido.

## Capabilities

### New Capabilities
- Ninguna.

### Modified Capabilities
- `vehiculos`: el historial en vivo tiene un tope de 500 posiciones.

## Impact

- **Backend:** nada nuevo.
- **App:** `HistoryCubit`.
- **Dependencias:** ninguna.

## Fuera de alcance

- Ver más de 500 posiciones en el detalle: para un día completo están los recorridos de "Viajes".
- El tope de 5.000 posiciones de un recorrido.
