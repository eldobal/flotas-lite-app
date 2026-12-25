# Spec Delta

## ADDED Requirements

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
