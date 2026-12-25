# Design

## Context

Ver proposal.md, sección Why.

- `RouteCubit` carga hasta 5.000 posiciones, de la más nueva a la más antigua: el comienzo es `items.last`.
- La página recibe el `id` del vehículo y el viaje, no el `Vehicle` que pide `vehicleMarker`.
- `formatTime` no muestra segundos.

## Goals / Non-Goals

**Goals:**
- Arrastrar con fluidez en un recorrido de 5.000 posiciones.

**Non-Goals:**
- Interpolar entre posiciones: el vehículo solo se muestra donde el GPS informó.

## Decisions

Todo vive en `presentation`; `domain`, `data` y `core/router.dart` no cambian.

**1. La posición elegida es estado local de la página.** Es un índice que no sobrevive a la pantalla ni pide datos. Se descartó ponerlo en `RouteCubit`, que solo se ocupa de cargar.

**2. El paso es una función pura en `route_cubit.dart`.** Recibe las posiciones, el índice y el sentido, y devuelve el índice nuevo. Así se prueba sin pantalla. Se descartó avanzar una posición por toque: con el simulador serían 30 toques por minuto de viaje. El ajuste fino lo da el deslizador.

**3. El disco con el rumbo se separa de `vehicleMarker` y se reusa sin patente.** La patente taparía "Salida" y "Llegada", que se dibujan en el mismo lugar. Se descartó crear un `Vehicle` ficticio. El vehículo se dibuja encima de las puntas.

**4. Dos líneas: el recorrido completo atenuado y, encima, el tramo hecho en color pleno.** `RouteLine` recibe si va atenuada. La completa no cambia al mover el vehículo; solo se rehace el tramo hecho.

**5. Al mover el vehículo se reconstruyen sus capas y el panel, no `AppMap`.** El índice va en un `ValueNotifier` que escuchan el tramo, el marcador y el panel.

**6. Si el vehículo sale de los límites visibles, el mapa se mueve con `MapController.move` y el zoom actual.** Se descartó `MapGlide`: al arrastrar, cada posición reiniciaría su animación de 500 ms.

**7. `Slider` de Material con `semanticFormatterCallback`.** Lee la hora en vez del porcentaje. Con una sola posición no se crea.

## Risks / Trade-offs

- [Rehacer un tramo de hasta 5.000 puntos en cada movimiento] → flutter_map simplifica las líneas. Se mide en el simulador con un recorrido de ese tamaño antes de cerrar.
- [Con 5.000 posiciones, cada píxel del deslizador salta unas 15] → Los botones permiten acercarse de a 1 minuto.
- [El panel le quita alto al mapa con letra grande] → Se revisa al 150 %.
