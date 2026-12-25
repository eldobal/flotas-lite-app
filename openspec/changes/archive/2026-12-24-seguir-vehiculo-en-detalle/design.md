# Design

## Context

El mapa principal ya desliza y sigue al vehículo, con el código dentro de `_MapPageState` (ver el cambio `centrar-vehiculo-seleccionado`). El mapa del detalle no tiene controlador y su marcador no es tocable.

## Goals / Non-Goals

**Goals:** el mismo deslizado en el detalle (ver specs).

**Non-Goals:** cambiar cómo se comporta el mapa principal.

## Decisions

- **Sacar el deslizado a `core/widgets`** para que lo usen los dos mapas, interpolando también el zoom (en el mapa principal no cambia). Se descartó copiarlo en el detalle.
- **`AppMap` avisa cuando el mapa se mueve a mano** (`core`), con el `hasGesture` de `flutter_map`. Es lo que detiene el seguimiento. Cuenta solo lo que mueve una mano, según el origen del evento: la inercia posterior no, porque soltaría al vehículo recién retomado. Se descartó un botón: es un control más y el gesto ya expresa la intención.
- **El estado "siguiendo" vive en el widget del mapa del detalle** (`presentation`): es de la pantalla, no de la flota.

## Risks / Trade-offs

- Un toque leve que arrastre el mapa detiene el seguimiento → se retoma tocando el marcador.
- Con un recorrido largo el encuadre inicial es lejano y un nivel de zoom se nota poco → se puede subir después.
