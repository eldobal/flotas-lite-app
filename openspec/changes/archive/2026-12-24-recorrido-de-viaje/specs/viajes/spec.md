# Spec Delta

## ADDED Requirements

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
