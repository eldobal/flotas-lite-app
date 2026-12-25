# Proposal

## Why

El detalle de un vehículo muestra por dónde pasó, pero no cuánto anduvo, en qué viajes ni dónde se detuvo. El backend ya lo calcula y la app no lo usa.

## What Changes

- El detalle del vehículo suma el botón "Viajes", que abre una pantalla nueva.
- La pantalla muestra un día a la vez: kilómetros, cantidad de viajes y una lista de viajes y paradas en orden de hora.
- Abre en hoy. Se puede ir a cualquiera de los 29 días anteriores con flechas o con un calendario.

## Capabilities

### New Capabilities
- `viajes`: revisar los viajes, las paradas y la distancia de un vehículo por día.

### Modified Capabilities
- Ninguna.

## Impact

- **Backend:** necesita `GET /api/vehicles/{id}/trips?from=...&to=...`. Ya existe desde `ee15088`. Las reglas que separan viajes y paradas son del servidor y la app no las repite.
- **App:** entidades de viaje y parada, repositorio, cubit y página nuevos en `vehicles`; una ruta nueva y un botón en el detalle.
- **Dependencias:** ninguna.

## Fuera de alcance

- Dibujar un viaje en el mapa: es el cambio `recorrido-de-viaje`, que depende de este.
- Actualizar la pantalla en vivo: muestra lo calculado al abrirla y se actualiza deslizando.
- Unir un viaje que cruza la medianoche: cada día muestra su parte.
- Rangos de varios días, comparar vehículos o exportar.
- Dirección de las paradas: el servidor solo entrega coordenadas.
