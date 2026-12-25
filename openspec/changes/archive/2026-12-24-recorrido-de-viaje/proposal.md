# Proposal

## Why

La lista de viajes dice cuándo y cuánto anduvo un vehículo, pero no por dónde. El mapa del detalle solo alcanza las últimas 500 posiciones, así que un viaje de ayer no se puede ver.

## What Changes

- Al tocar un viaje se abre un mapa con su recorrido, la salida y la llegada.
- Si el viaje tiene más de 5.000 posiciones, se dibujan las más recientes y se avisa desde qué hora.

## Capabilities

### New Capabilities
- Ninguna. La capacidad `viajes` la crea el cambio `viajes-y-paradas`, que debe aplicarse y archivarse antes que este.

### Modified Capabilities
- `viajes`: un viaje se puede ver en el mapa.

## Impact

- **Backend:** necesita `GET /api/vehicles/{id}/positions` con `from`, `to`, `before`, `beforeId` y `limit`. Ya existe desde `ee15088`.
- **App:** repositorio, cubit y página nuevos en `vehicles`, y una ruta nueva.
- **Dependencias:** ninguna.

## Fuera de alcance

- Dibujar completos los viajes de más de 5.000 posiciones: para eso convendría que el backend entregara el recorrido simplificado.
- Ver en el mapa una parada o el día entero.
- Reproducir el viaje animado o colorearlo según la velocidad.
- Cambiar el historial del detalle, que sigue con las últimas 500 posiciones y en vivo.
