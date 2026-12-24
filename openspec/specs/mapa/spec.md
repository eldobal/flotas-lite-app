# mapa Specification

## Purpose

Ver de un vistazo dónde está cada vehículo activo de la flota, hacia dónde va, si excede su velocidad y qué geocercas hay cerca.

## Requirements

### Requirement: Vehículos en el mapa
El sistema SHALL mostrar en el mapa cada vehículo activo que tenga al menos una posición, con su patente y su rumbo. Los vehículos desactivados o sin posiciones MUST NOT aparecer.

#### Scenario: Vehículo en marcha
- **WHEN** SIM-001 está activo y su última posición tiene rumbo 90°
- **THEN** su marcador muestra "SIM-001" y una flecha hacia el este

#### Scenario: Posición sin rumbo
- **WHEN** la última posición no trae rumbo
- **THEN** el marcador muestra un círculo en vez de la flecha

#### Scenario: Nada que mostrar
- **WHEN** ningún vehículo activo tiene posiciones
- **THEN** se muestra "Ningún vehículo activo ha enviado su posición todavía."

### Requirement: Movimiento en vivo
El sistema SHALL mover cada marcador al recibir una posición nueva, y SHALL ignorar una posición anterior a la que ya muestra.

#### Scenario: Posición atrasada
- **WHEN** el marcador muestra la posición de las 10:05 y llega una de las 10:03
- **THEN** el marcador no se mueve

#### Scenario: Vehículo desconocido
- **WHEN** llega una posición de un vehículo que no está en la lista
- **THEN** la app vuelve a pedir los vehículos para incluirlo

### Requirement: Exceso de velocidad
El sistema SHALL mostrar en rojo el marcador de un vehículo cuya última velocidad supere su límite, y SHALL decirlo también al lector de pantalla.

#### Scenario: Sobre el límite
- **WHEN** un vehículo con límite de 60 km/h informa 72 km/h
- **THEN** su marcador se muestra rojo y se lee como "SIM-001, exceso de velocidad"

#### Scenario: Justo en el límite
- **WHEN** un vehículo con límite de 60 km/h informa 60 km/h
- **THEN** su marcador se muestra con el color normal

### Requirement: Encuadre de la flota
El sistema SHALL encuadrar la flota cuando pasa de no haber vehículos visibles a haber alguno. Mientras haya alguno visible, MUST NOT mover el mapa por su cuenta. SHALL ofrecer "Ver toda la flota" para volver a encuadrarla. Sin posiciones, SHALL mostrar Santiago.

#### Scenario: Mapa movido a mano
- **WHEN** se acerca el mapa a una calle y llegan posiciones nuevas
- **THEN** el mapa se queda donde estaba

#### Scenario: Ver toda la flota
- **WHEN** se toca "Ver toda la flota"
- **THEN** el mapa muestra todos los vehículos visibles

### Requirement: Resumen de un vehículo
Al tocar un marcador, el sistema SHALL mostrar patente, nombre, velocidad con su límite y hora de la última posición, actualizados en vivo, con acceso al detalle.

#### Scenario: Tocar un marcador
- **WHEN** se toca el marcador de SIM-003, que va a 23 km/h con límite de 50 km/h
- **THEN** se muestra "23 km/h (límite 50 km/h)", la hora de la última posición y "Ver detalle"

### Requirement: Geocercas en el mapa
El sistema SHALL dibujar en el mapa las geocercas activas con su nombre. Las desactivadas MUST NOT dibujarse.

#### Scenario: Geocerca desactivada
- **WHEN** se desactiva la geocerca "Zona prueba"
- **THEN** deja de verse en el mapa

### Requirement: Mapa base
El sistema SHALL usar un mapa base claro, también con el tema oscuro, sin rotación y con la atribución "© OpenStreetMap contributors" visible.

#### Scenario: Tema oscuro
- **WHEN** el teléfono usa el tema oscuro
- **THEN** los marcadores y las geocercas conservan sus colores y se distinguen sobre el mapa claro
