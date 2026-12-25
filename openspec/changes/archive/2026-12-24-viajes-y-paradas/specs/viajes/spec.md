# Spec Delta

## Purpose

Saber cuánto anduvo un vehículo en un día, en qué viajes lo hizo y cuándo estuvo detenido, sin revisar su recorrido punto por punto.

## ADDED Requirements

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
