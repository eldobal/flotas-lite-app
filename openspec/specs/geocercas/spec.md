# geocercas Specification

## Purpose

Definir zonas dibujadas en el mapa para que el servidor avise cuando un vehículo entra o sale de ellas.

## Requirements

### Requirement: Lista de geocercas
El sistema SHALL listar todas las geocercas con su nombre y con qué avisa cada una: al entrar, al salir, ambas o ninguna.

#### Scenario: Avisos de una geocerca
- **WHEN** una geocerca activa avisa al entrar pero no al salir
- **THEN** la lista muestra "Avisa al entrar"

#### Scenario: Geocerca desactivada
- **WHEN** una geocerca está desactivada
- **THEN** la lista muestra "Desactivada" en lugar de sus avisos

### Requirement: Dibujar el borde
El sistema SHALL permitir dibujar la geocerca tocando sus esquinas en orden sobre el mapa, quitar una esquina tocándola, quitar la última y borrar todo el dibujo. SHALL exigir al menos 3 esquinas para continuar.

#### Scenario: Pocas esquinas
- **WHEN** el dibujo tiene 2 esquinas
- **THEN** "Continuar" está deshabilitado

#### Scenario: Quitar una esquina
- **WHEN** el dibujo tiene 4 esquinas y se toca la segunda
- **THEN** quedan las otras 3, en el mismo orden

### Requirement: Crear una geocerca
El sistema SHALL pedir un nombre de 1 a 100 caracteres y permitir elegir si avisa al entrar y al salir. Los dos avisos SHALL venir activados.

#### Scenario: Geocerca nueva
- **WHEN** se dibujan 3 esquinas, se escribe "Bodega" y se toca "Guardar"
- **THEN** "Bodega" aparece en la lista con "Avisa al entrar y al salir" y se dibuja en el mapa

#### Scenario: Borde que se cruza
- **WHEN** el servidor rechaza el dibujo porque sus lados se cruzan
- **THEN** se muestra "Corrige el dibujo:" seguido del motivo, el dibujo se conserva al cerrar el formulario para corregirlo, y el nombre escrito se pierde

### Requirement: Forma enviada al servidor
El sistema SHALL enviar el borde como un polígono GeoJSON, con cada punto como [longitud, latitud] y el último punto igual al primero.

#### Scenario: Triángulo
- **WHEN** se guarda una geocerca con 3 esquinas
- **THEN** el servidor recibe un anillo de 4 puntos cuyo primero y último son iguales

### Requirement: Editar una geocerca
El sistema SHALL permitir cambiar el borde, el nombre y los avisos de una geocerca. SHALL conservar sus zonas interiores excluidas, aunque la app no permita dibujarlas, y si está activa o no.

#### Scenario: Geocerca con un hueco
- **WHEN** se cambia el nombre de una geocerca que tiene una zona interior excluida
- **THEN** el servidor recibe el nombre nuevo y la misma zona interior

#### Scenario: Otra persona la desactivó
- **WHEN** otra persona desactiva una geocerca y después se le cambia el nombre en un teléfono que aún la muestra activa
- **THEN** el servidor recibe el nombre nuevo y la geocerca sigue desactivada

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
Al salir del editor con un dibujo distinto del inicial, el sistema SHALL preguntar "Descartar el dibujo" antes de cerrarlo. Si el dibujo no cambió, SHALL salir sin preguntar. MUST NOT permitir cerrar el formulario mientras se espera la respuesta de un guardado.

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

#### Scenario: Salir mientras se guarda
- **WHEN** se intenta cerrar el formulario antes de que responda el servidor
- **THEN** sigue abierto hasta la respuesta, y se guarda una sola geocerca
