# Proposal

## Why

El recorrido de un viaje se ve como una línea completa: no se sabe dónde estaba el vehículo a cierta hora, a qué velocidad iba ni en qué sentido pasó por cada calle.

## What Changes

- El recorrido muestra el vehículo sobre la línea, con su rumbo, y debajo del mapa la hora y la velocidad en ese punto. Se abre en el comienzo.
- Dos botones, "Retroceder 1 minuto" y "Adelantar 1 minuto", mueven el vehículo por el trayecto.
- Un deslizador lo lleva a cualquier posición del viaje.
- El tramo ya recorrido se ve en color pleno y lo que falta, atenuado.
- Si el mapa está acercado y el vehículo sale de la vista, el mapa lo sigue.

## Capabilities

### New Capabilities
- Ninguna.

### Modified Capabilities
- `viajes`: el recorrido de un viaje se puede ver paso a paso.

## Impact

- **Backend:** nada nuevo. Las posiciones que ya se cargan traen hora, velocidad y rumbo.
- **App:** la página del recorrido, el marcador del vehículo y la línea del mapa.
- **Dependencias:** ninguna.

## Supuestos

- Una etapa es un avance de 1 minuto, no cada posición: un GPS puede enviar 30 por minuto y harían falta 30 toques para avanzar uno.

## Fuera de alcance

- Reproducción automática y su velocidad.
- Dividir el viaje en tramos con nombre, por ejemplo por calle o por geocerca.
- Recorrer paso a paso el historial del detalle del vehículo.
- Destacar los excesos de velocidad en la línea.
