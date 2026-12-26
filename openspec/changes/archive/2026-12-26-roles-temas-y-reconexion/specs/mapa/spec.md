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
- **WHEN** quien usa la app es administrador o tiene un vehículo asignado, y ningún vehículo activo ha enviado su posición todavía
- **THEN** se muestra "Ningún vehículo activo ha enviado su posición todavía."

#### Scenario: Vehículo sin señal
- **WHEN** la última posición de SIM-002 es de hace 7 minutos
- **THEN** su marcador se ve gris, sigue mostrando "SIM-002" y su flecha, y se lee como "SIM-002, sin señal"

#### Scenario: Vehículo sin señal desde hace días
- **WHEN** la última posición de SIM-002 es de hace 2 días
- **THEN** su marcador sigue gris y se lee como "SIM-002, sin señal", sin cambiar el texto de tiempo

### Requirement: Geocercas en el mapa
El sistema SHALL dibujar en el mapa del administrador las geocercas activas con su nombre. El conductor ve el mapa sin geocercas. Las desactivadas MUST NOT dibujarse.

#### Scenario: Geocerca desactivada
- **WHEN** se desactiva la geocerca "Zona prueba"
- **THEN** deja de verse en el mapa

#### Scenario: Mapa del conductor
- **WHEN** un conductor abre el mapa y existe la geocerca activa "Bodega"
- **THEN** ve su vehículo y no ve "Bodega" ni un error
