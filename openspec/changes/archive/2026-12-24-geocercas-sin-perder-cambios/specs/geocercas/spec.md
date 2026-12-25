# Spec Delta

## ADDED Requirements

### Requirement: Reintentar sin duplicar
Si se crea una geocerca y no llega respuesta del servidor, el sistema SHALL mostrar el error y conservar el dibujo y lo escrito. Al volver a guardar desde el mismo editor, SHALL revisar antes las geocercas del servidor. Si la del intento anterior ya está, SHALL actualizarla con los datos actuales en vez de crear otra. Si no puede revisarlas, MUST NOT crear nada.

#### Scenario: El servidor sí la había guardado
- **WHEN** se guarda "Bodega", el servidor la crea, la respuesta se pierde y se toca "Guardar" otra vez
- **THEN** el servidor tiene una sola "Bodega" y el editor se cierra

#### Scenario: Se corrige algo antes de reintentar
- **WHEN** la respuesta de "Bodega" se pierde, se cambia el nombre a "Bodega norte" y se guarda otra vez
- **THEN** el servidor tiene una sola geocerca nueva, llamada "Bodega norte"

#### Scenario: El servidor no la había guardado
- **WHEN** se guarda "Bodega" sin conexión, la conexión vuelve y se toca "Guardar" otra vez
- **THEN** el servidor crea una sola "Bodega"

#### Scenario: Sigue sin conexión
- **WHEN** se vuelve a guardar y todavía no hay conexión
- **THEN** se muestra "No se pudo conectar con el servidor. Revisa tu conexión." y el servidor no recibe otra creación

#### Scenario: Ya existía otra con el mismo nombre
- **WHEN** ya había una "Bodega" antes de crear la nueva, y la respuesta de la nueva se pierde sin que el servidor la guarde
- **THEN** al reintentar se crea la nueva y la anterior no cambia

### Requirement: Salir sin perder el dibujo
Al salir del editor con un dibujo distinto del inicial, el sistema SHALL preguntar "Descartar el dibujo" antes de cerrarlo. Si el dibujo no cambió, SHALL salir sin preguntar.

#### Scenario: Cancelar la salida
- **WHEN** hay 5 esquinas nuevas, se toca "Atrás" y se elige "Cancelar"
- **THEN** el editor sigue abierto con las 5 esquinas

#### Scenario: Confirmar la salida
- **WHEN** hay 5 esquinas nuevas, se toca "Atrás" y se elige "Descartar"
- **THEN** se vuelve a la lista y el servidor no recibe nada

#### Scenario: Sin cambios
- **WHEN** se abre una geocerca para editarla y se toca "Atrás" sin tocar el dibujo
- **THEN** se vuelve a la lista sin preguntar

#### Scenario: Guardar
- **WHEN** se guarda una geocerca con el dibujo cambiado
- **THEN** el editor se cierra sin preguntar

## MODIFIED Requirements

### Requirement: Desactivar y reactivar
El sistema SHALL permitir desactivar una geocerca, tras confirmar, y reactivarla sin confirmar. Al reactivarla SHALL conservar el nombre, el borde y los avisos que el servidor tenga en ese momento. Las geocercas no se pueden borrar.

#### Scenario: Reactivar
- **WHEN** se toca "Reactivar" en una geocerca desactivada
- **THEN** vuelve a mostrar sus avisos en la lista y a dibujarse en el mapa

#### Scenario: Otra persona cambió el borde
- **WHEN** otra persona cambia el borde de una geocerca desactivada y después se toca "Reactivar" en un teléfono que aún muestra el borde anterior
- **THEN** la geocerca queda activa con el borde nuevo, y ese borde se ve en la lista y en el mapa

#### Scenario: Reactivar sin conexión
- **WHEN** se toca "Reactivar" sin conexión
- **THEN** se muestra "No se pudo conectar con el servidor. Revisa tu conexión." y la geocerca sigue desactivada
