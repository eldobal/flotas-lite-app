# Design

## Context

Ver proposal.md, sección Why. La API no tiene una forma de reconocer un envío repetido: cada `POST` crea una geocerca, y dos pueden llamarse igual. `ApiException.status` es nulo cuando no llegó respuesta, y en ese caso no se sabe si se guardó. Con un 5xx tampoco es seguro.

## Goals / Non-Goals

**Goals:**
- Resolverlo sin cambios en el backend.

**Non-Goals:**
- Detectar ediciones simultáneas de una misma geocerca.

## Decisions

**1. El editor recuerda el intento sin respuesta (presentation).** `GeofenceCreation` guarda el nombre y el borde enviados. Al reintentar, recarga la lista y busca una geocerca con ese nombre y ese borde. Si aparece, la edita con `save`; si no, crea. Los bordes se comparan con una tolerancia de una millonésima de grado (unos 10 cm), porque PostGIS puede redondear. Vive en el editor y no en `GeofencesCubit`: si se abandona, el siguiente dibujo no debe pisar esa geocerca. Un 4xx borra el recuerdo, porque es un rechazo; sin respuesta o con un 5xx se conserva. Se descartó comparar con los ids que ya existían: la lista en pantalla puede estar atrasada y se editaría la geocerca de otra persona.

**2. La revisión exige una carga correcta.** Si la lista no se pudo leer, se muestra ese error y no se envía nada. Solo así "no está" significa que no se guardó.

**3. Reactivar lee antes de escribir (`GeofencesCubit`).** Pide `GET /api/geofences`, toma la geocerca por id y envía esa versión con `active: true`. Se usa la lista, que el repositorio ya ofrece, en vez de agregar una lectura por id. Entre la lectura y el envío queda un margen de milisegundos.

**4. `GeofenceRepository` ofrece `onReconnected` (domain y data).** Igual que los de vehículos y alertas, y `GeofencesCubit` lo escucha para recargar. El editor ya copia la geocerca al abrirse, así que una recarga no toca el dibujo.

**5. `PopScope` en el editor (presentation).** `canPop` es verdadero solo si las esquinas son iguales a las iniciales. Usa el `confirm` de siempre. En iPhone también evita cerrar el editor al arrastrar el mapa desde el borde. `context.pop()` después de guardar no pasa por `PopScope`.

## Risks / Trade-offs

- [El servidor procesa el primer envío después de que el reintento revisó la lista] → Se duplicaría. Exige más de 15 s de demora en el servidor; la solución completa es una clave de envío en el backend.
- [Ya existe otra geocerca con el mismo nombre y el mismo borde] → El reintento la editaría. Dibujar dos veces las mismas esquinas a mano es muy improbable.
- [Una petición más por reconexión y por reactivación] → La lista de geocercas es corta.
