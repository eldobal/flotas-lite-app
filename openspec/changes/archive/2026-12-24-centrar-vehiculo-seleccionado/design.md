# Design

## Context

La hoja se abre con `showModalBottomSheet` e `isScrollControlled`, así que su alto depende del contenido y del tamaño de letra. Se abre en el navegador de la pestaña, por lo que su borde inferior coincide con el del mapa. Todo el cambio vive en `presentation` (`map_page.dart`).

## Goals / Non-Goals

**Goals:** centrar y seguir según el alto real de la hoja (ver specs).

**Non-Goals:** seguimiento con la hoja cerrada y animación del zoom.

## Decisions

- **Medir la hoja, no suponer un porcentaje.** Una `GlobalKey` en el contenido, una nueva por apertura, y se mide tras dibujar (`addPostFrameCallback`). Al abrir, la hoja aún está subiendo, así que se usa su alto (más los 48 px del asa), no su posición. Un porcentaje fijo fallaría con letra grande.
- **`MapController.move` con `offset`** `Offset(0, (arriba - alto) / 2)` y el zoom actual. `arriba` es el mismo margen que usa "Ver toda la flota". Se descartó `fitTo` de un punto porque cambia el zoom.
- **Deslizado con un `AnimationController` propio** de 500 ms y curva `easeOut`, que llama a `move` en cada cuadro. El desplazamiento de la hoja también se multiplica por el avance: `move` con `offset` desplaza el punto respecto al centro, así que aplicarlo entero en el primer cuadro haría saltar el mapa.
- **Cerrar la hoja detiene el deslizado.** Si no, el mapa seguiría moviéndose hasta 500 ms después de cerrarla. La API pública de `MapController` no tiene movimiento animado; el que existe está en `MapControllerImpl`, que no se usa directamente.
- **Mover `_showSummary` a `_MapPageState`**, que tiene el controlador del mapa y guarda el vehículo seleccionado hasta que la hoja se cierra.
- **Seguir con un `BlocListener` sobre `FleetCubit`** que actúa solo si cambia la posición del seleccionado. Se descartó un temporizador.

## Risks / Trade-offs

- Con letra muy grande la hoja puede ocupar casi toda la pantalla → el vehículo queda bajo el título; no se achica la hoja.
- El fondo de la hoja oscurece el mapa → se deja como está.
- Con la hoja abierta, la barrera modal impide arrastrar el mapa; al cerrarla, el deslizado se detiene. No hay conflicto entre el arrastre y el seguimiento.
- Mientras la hoja se cierra el mapa ya recibe toques y podría abrirse otra → por eso la clave es nueva en cada apertura.
