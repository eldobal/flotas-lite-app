# Spec Delta

## MODIFIED Requirements

### Requirement: Vehículos en el mapa
El sistema SHALL mostrar en el mapa cada vehículo activo que tenga al menos una posición, con su patente y su rumbo. Los vehículos desactivados o sin posiciones MUST NOT aparecer. Un vehículo cuya última posición tiene más de 5 minutos SHALL verse en gris, con su patente y su rumbo.

#### Scenario: Vehículo en marcha
- **WHEN** SIM-001 está activo y su última posición tiene rumbo 90°
- **THEN** su marcador muestra "SIM-001" y una flecha hacia el este

#### Scenario: Posición sin rumbo
- **WHEN** la última posición no trae rumbo
- **THEN** el marcador muestra un círculo en vez de la flecha

#### Scenario: Nada que mostrar
- **WHEN** ningún vehículo activo ha enviado su posición todavía
- **THEN** se muestra "Ningún vehículo activo ha enviado su posición todavía."

#### Scenario: Vehículo sin señal
- **WHEN** la última posición de SIM-002 es de hace 7 minutos
- **THEN** su marcador se ve gris, sigue mostrando "SIM-002" y su flecha, y se lee como "SIM-002, sin señal"

#### Scenario: Vehículo sin señal desde hace días
- **WHEN** la última posición de SIM-002 es de hace 2 días
- **THEN** su marcador sigue gris y se lee como "SIM-002, sin señal", sin cambiar el texto de tiempo

### Requirement: Exceso de velocidad
El sistema SHALL mostrar en rojo el marcador de un vehículo cuya última velocidad supere su límite, y SHALL decirlo también al lector de pantalla. Un vehículo sin señal reciente MUST NOT mostrarse en rojo, porque su última velocidad ya no es actual.

#### Scenario: Sobre el límite
- **WHEN** un vehículo con límite de 60 km/h informa 72 km/h
- **THEN** su marcador se muestra rojo y se lee como "SIM-001, exceso de velocidad"

#### Scenario: Justo en el límite
- **WHEN** un vehículo con límite de 60 km/h informa 60 km/h
- **THEN** su marcador se muestra con el color normal

#### Scenario: Sin señal y sobre el límite
- **WHEN** SIM-001, con límite de 60 km/h, informó 72 km/h hace 8 minutos
- **THEN** su marcador se muestra gris y se lee como "SIM-001, sin señal"

### Requirement: Resumen de un vehículo
Al tocar un marcador, el sistema SHALL mostrar patente, nombre, velocidad con su límite y hora de la última posición, actualizados en vivo, con acceso al detalle. Si la última posición tiene más de 5 minutos, SHALL mostrar "Sin señal desde hace" seguido del tiempo sin señal, en minutos, horas o días con las mismas unidades que la lista, en lugar de la velocidad. Si no hay conexión en vivo, SHALL mostrar "Sin datos desde hace" con el mismo tiempo en ese lugar.

#### Scenario: Tocar un marcador
- **WHEN** se toca el marcador de SIM-003, que va a 23 km/h con límite de 50 km/h
- **THEN** se muestra "23 km/h (límite 50 km/h)", la hora de la última posición y "Ver detalle"

#### Scenario: Tocar un marcador sin señal
- **WHEN** se toca el marcador de SIM-003, cuya última posición es de hace 15 minutos
- **THEN** se muestra "Sin señal desde hace 15 min" en lugar de la velocidad, la hora de la última posición y "Ver detalle"

#### Scenario: Tocar un marcador sin señal desde hace días
- **WHEN** se toca el marcador de SIM-003, cuya última posición es de hace 2 días
- **THEN** se muestra "Sin señal desde hace 2 días" en lugar de la velocidad
