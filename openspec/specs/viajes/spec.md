# viajes Specification

## Purpose

Saber cuánto anduvo un vehículo en un día, en qué viajes lo hizo y cuándo estuvo detenido, sin revisar su recorrido punto por punto.

## Requirements

### Requirement: Viajes de un vehículo
El detalle de un vehículo, activo o desactivado, SHALL ofrecer "Viajes", que abre los de hoy. El sistema SHALL mostrar los kilómetros y la cantidad de viajes del día, y debajo sus viajes y paradas del más temprano al más tardío.

#### Scenario: Día con viajes y una parada
- **WHEN** SIM-001 hizo hoy un viaje de 14,1 km de 8:10 a 8:52, paró hasta las 9:20 y anduvo 16,8 km hasta las 10:05
- **THEN** se lee "30,9 km · 2 viajes" y se ven tres filas en orden: viaje, parada y viaje

#### Scenario: Datos de un viaje
- **WHEN** un viaje fue de 8:10 a 8:52, con 14,1 km y máxima de 58 km/h
- **THEN** su fila muestra "8:10 – 8:52" y "14,1 km · máx. 58 km/h"

#### Scenario: Datos de una parada
- **WHEN** una parada fue de 8:52 a 10:42
- **THEN** su fila muestra "8:52 – 10:42" y "Parada de 1 h 50 min"

#### Scenario: Un solo viaje
- **WHEN** el día tiene un viaje de 14,1 km
- **THEN** se lee "14,1 km · 1 viaje"

#### Scenario: Día sin movimiento
- **WHEN** el vehículo no envió posiciones ese día
- **THEN** se muestra "Sin viajes ni paradas este día." con el botón "Actualizar"

### Requirement: Elegir el día
El sistema SHALL permitir ver hoy y los 29 días anteriores, porque el servidor borra las posiciones de más de 30 días. SHALL ofrecer "Día anterior", "Día siguiente" y un calendario al tocar la fecha.

#### Scenario: Ir a ayer
- **WHEN** se está en hoy y se toca "Día anterior"
- **THEN** la fecha dice "Ayer" y se ven los viajes de ayer

#### Scenario: Límites
- **WHEN** se está en hoy
- **THEN** "Día siguiente" está deshabilitado; y en el día 29 anterior a hoy lo está "Día anterior"

#### Scenario: Pasa la medianoche con la pantalla abierta
- **WHEN** se abre en hoy a las 23:50 y se sigue viendo a las 8:00 del día siguiente
- **THEN** la fecha dice "Ayer" y "Día siguiente" se puede tocar

#### Scenario: Elegir en el calendario
- **WHEN** el 24 de diciembre se toca la fecha y se elige el 10 de diciembre
- **THEN** se ven los viajes del 10 de diciembre

#### Scenario: Cambiar de día durante una carga
- **WHEN** se toca "Día anterior" dos veces y la respuesta del primer día llega al final
- **THEN** se ven solo los viajes del segundo día, con su fecha

### Requirement: Día según el teléfono
El sistema SHALL pedir el día completo en la hora local del teléfono, de medianoche a medianoche, y mostrar las horas en esa zona. Un viaje que cruza la medianoche SHALL verse en cada día con la parte que le corresponde.

#### Scenario: Teléfono en Chile
- **WHEN** se ve el 23 de diciembre en un teléfono en UTC−3
- **THEN** el servidor recibe un rango que empieza el 23 a las 03:00 UTC y termina justo antes del 24 a las 03:00 UTC

#### Scenario: Día del cambio de hora
- **WHEN** se ve un día que dura 23 o 25 horas por el cambio de hora
- **THEN** se pide ese día completo, sin horas del anterior ni del siguiente

#### Scenario: Viaje que cruza la medianoche
- **WHEN** un viaje va de las 23:30 del 22 a las 0:40 del 23
- **THEN** el 22 muestra la parte anterior a la medianoche y el 23, la posterior

### Requirement: Carga y errores de los viajes
La pantalla SHALL distinguir entre cargando, vacía, con error y con datos, y actualizarse al deslizar hacia abajo. MUST NOT mostrar los viajes de un día bajo la fecha de otro, tampoco mientras carga o si falla.

#### Scenario: Sin conexión al abrir
- **WHEN** se abre "Viajes" sin conexión
- **THEN** se muestran "No se pudo conectar con el servidor. Revisa tu conexión." y "Reintentar"

#### Scenario: Falla al cambiar de día
- **WHEN** se ven los viajes de hoy, se toca "Día anterior" y el servidor responde 500
- **THEN** la fecha dice "Ayer", se muestra "El servidor respondió con un error (500)." con "Reintentar" y no se ve ningún viaje de hoy

#### Scenario: Falla al actualizar
- **WHEN** se ven los viajes de hoy y al deslizar para actualizar falla la conexión
- **THEN** los viajes siguen en pantalla, con el error y "Reintentar" encima

#### Scenario: Viaje en curso
- **WHEN** SIM-001 está en marcha con la pantalla abierta
- **THEN** la lista no cambia sola, y al deslizar para actualizar el viaje incluye lo nuevo

### Requirement: Recorrido de un viaje
Al tocar un viaje de la lista, el sistema SHALL abrir un mapa encuadrado en su recorrido, con la salida y la llegada marcadas, y con su horario, distancia y velocidad máxima. Las paradas no se pueden tocar.

#### Scenario: Ver un viaje
- **WHEN** se toca el viaje de SIM-001 de 8:10 a 8:52, con 14,1 km y máxima de 58 km/h
- **THEN** se ve su recorrido completo en el mapa, con "Salida" y "Llegada", "8:10 – 8:52" y "14,1 km · máx. 58 km/h"

#### Scenario: Solo ese viaje
- **WHEN** SIM-001 hizo otro viaje de 9:20 a 10:05
- **THEN** el recorrido abierto no incluye posiciones posteriores a las 8:52

#### Scenario: Vehículo en marcha
- **WHEN** llegan posiciones en vivo con el recorrido abierto
- **THEN** el recorrido y el mapa no cambian

#### Scenario: Volver
- **WHEN** se vuelve atrás desde el recorrido de un viaje de ayer
- **THEN** se ve la lista de ayer, sin volver a cargarla

### Requirement: Recorridos largos
El sistema SHALL reunir todas las posiciones del viaje aunque el servidor las entregue por partes, hasta 5.000. Si hay más, SHALL dibujar las 5.000 más recientes y avisar desde qué hora, sin marcar la salida.

#### Scenario: Viaje de varias páginas
- **WHEN** un viaje tiene 1.260 posiciones y el servidor entrega 500 por petición
- **THEN** se hacen 3 peticiones y el recorrido pasa por las 1.260, sin repetir ni saltar ninguna

#### Scenario: Posiciones con la misma hora
- **WHEN** dos posiciones tienen la misma hora y quedan en páginas distintas
- **THEN** el recorrido pasa por las dos, una sola vez por cada una

#### Scenario: Viaje demasiado largo
- **WHEN** un viaje de 0:00 a 15:00 tiene 27.000 posiciones y las 5.000 más recientes empiezan a las 12:13
- **THEN** se hacen 10 peticiones, se dibujan esas 5.000 y se lee "Recorrido parcial: desde las 12:13" (a la 1:05, "desde la 1:05")

### Requirement: Carga y errores del recorrido
Mientras reúne las posiciones, el sistema SHALL indicar que está cargando. Si una petición falla, SHALL mostrar el error y "Reintentar", sin dibujar un recorrido incompleto como si fuera el total.

#### Scenario: Sin conexión
- **WHEN** se toca un viaje sin conexión
- **THEN** se muestran "No se pudo conectar con el servidor. Revisa tu conexión." y "Reintentar", junto a los datos del viaje

#### Scenario: Falla a mitad de la carga
- **WHEN** la segunda de tres peticiones responde 500
- **THEN** se muestra "El servidor respondió con un error (500)." con "Reintentar", y no se dibuja nada

#### Scenario: Posiciones ya borradas
- **WHEN** el servidor ya borró las posiciones del viaje por antigüedad
- **THEN** se muestra "Ya no hay posiciones de este viaje."

### Requirement: Vehículo en el recorrido
El recorrido de un viaje SHALL mostrar el vehículo en una de sus posiciones, con su rumbo, y debajo del mapa la hora y la velocidad de esa posición. SHALL abrirse en la primera posición cargada. El tramo ya recorrido SHALL distinguirse del que falta.

#### Scenario: Al abrir
- **WHEN** se abre el viaje de 8:10 a 8:52 y su primera posición es de las 8:10, a 12 km/h
- **THEN** el vehículo está en "Salida", se lee "8:10" y "12 km/h", y toda la línea se ve atenuada

#### Scenario: A mitad del viaje
- **WHEN** el vehículo está en la posición de las 8:30
- **THEN** la línea se ve en color pleno hasta el vehículo y atenuada desde ahí hasta "Llegada"

#### Scenario: Posición sin velocidad ni rumbo
- **WHEN** la posición no trae velocidad ni rumbo
- **THEN** se lee "Sin velocidad" y el vehículo se ve como un círculo, sin flecha

#### Scenario: Recorrido parcial
- **WHEN** se lee "Recorrido parcial: desde las 12:13"
- **THEN** el vehículo empieza en la posición de las 12:13 y no se puede retroceder más

#### Scenario: Una sola posición
- **WHEN** el recorrido tiene una sola posición
- **THEN** se ven el vehículo, su hora y su velocidad, sin botones ni deslizador

### Requirement: Adelantar y retroceder
El sistema SHALL ofrecer "Retroceder 1 minuto" y "Adelantar 1 minuto". Adelantar SHALL llevar a la primera posición al menos 1 minuto posterior, o a la última si no hay. Retroceder SHALL llevar a la última posición al menos 1 minuto anterior, o a la primera si no hay.

#### Scenario: Adelantar
- **WHEN** hay una posición cada 10 segundos, el vehículo está en la de las 8:10:00 y se toca "Adelantar 1 minuto"
- **THEN** pasa a la de las 8:11:00 y se lee "8:11" con la velocidad de esa posición

#### Scenario: Retroceder
- **WHEN** hay una posición cada 10 segundos, el vehículo está en la de las 8:11:00 y se toca "Retroceder 1 minuto"
- **THEN** vuelve a la de las 8:10:00

#### Scenario: Hueco entre posiciones
- **WHEN** tras la posición de las 8:20 la siguiente es de las 8:23 y se toca "Adelantar 1 minuto"
- **THEN** el vehículo pasa a la de las 8:23

#### Scenario: Menos de un minuto para el final
- **WHEN** el vehículo está en la posición de las 8:51:30, la última es de las 8:52:00 y se toca "Adelantar 1 minuto"
- **THEN** el vehículo queda en "Llegada"

#### Scenario: Extremos
- **WHEN** el vehículo está en la primera posición
- **THEN** "Retroceder 1 minuto" está deshabilitado; y en la última lo está "Adelantar 1 minuto"

### Requirement: Deslizador del recorrido
El sistema SHALL ofrecer un deslizador que recorre todas las posiciones cargadas, de la primera a la última, y mueve el vehículo mientras se arrastra. Los botones y el deslizador SHALL indicar siempre la misma posición.

#### Scenario: Arrastrar
- **WHEN** se arrastra el deslizador hasta el final
- **THEN** el vehículo avanza por la línea mientras se arrastra y termina en "Llegada", con la hora y la velocidad de la última posición

#### Scenario: Después de tocar un botón
- **WHEN** se toca "Adelantar 1 minuto"
- **THEN** el deslizador avanza a la nueva posición

#### Scenario: Lector de pantalla
- **WHEN** el lector de pantalla enfoca el deslizador con el vehículo en la posición de las 8:30
- **THEN** lee "8:30" y no un porcentaje

### Requirement: El mapa sigue al vehículo del recorrido
Al adelantar, retroceder o arrastrar, el sistema SHALL mover el mapa solo si el vehículo queda fuera de la vista, y MUST conservar el acercamiento.

#### Scenario: Recorrido completo a la vista
- **WHEN** se ve el recorrido completo y se toca "Adelantar 1 minuto"
- **THEN** se mueve el vehículo y el mapa no

#### Scenario: Mapa acercado
- **WHEN** el mapa está acercado y al adelantar el vehículo queda fuera de la vista
- **THEN** el mapa se centra en el vehículo con el mismo acercamiento

### Requirement: Paso a paso sin conexión y con errores
Mover el vehículo por el recorrido SHALL usar solo las posiciones ya cargadas. Mientras carga, si falla o si no hay posiciones, el sistema MUST NOT mostrar los botones, el deslizador ni el vehículo.

#### Scenario: Se pierde la conexión
- **WHEN** el recorrido ya cargó, se pierde la conexión y se toca "Adelantar 1 minuto"
- **THEN** el vehículo avanza y no se envía ninguna petición al servidor

#### Scenario: Error del servidor
- **WHEN** el servidor responde 500 al cargar el recorrido
- **THEN** se ven "El servidor respondió con un error (500)." y "Reintentar", sin botones ni deslizador
