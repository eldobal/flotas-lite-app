# mapa Specification

## Purpose

Ver de un vistazo dónde está cada vehículo activo de la flota, hacia dónde va, si excede su velocidad y qué geocercas hay cerca.

## Requirements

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

### Requirement: Movimiento en vivo
El sistema SHALL mover cada marcador al recibir una posición nueva, y SHALL ignorar una posición anterior a la que ya muestra.

#### Scenario: Posición atrasada
- **WHEN** el marcador muestra la posición de las 10:05 y llega una de las 10:03
- **THEN** el marcador no se mueve

#### Scenario: Vehículo desconocido
- **WHEN** llega una posición de un vehículo que no está en la lista
- **THEN** la app vuelve a pedir los vehículos para incluirlo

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

### Requirement: Encuadre de la flota
El sistema SHALL encuadrar la flota cuando pasa de no haber vehículos visibles a haber alguno. Mientras haya alguno visible, MUST NOT mover el mapa por su cuenta, salvo para seguir al vehículo cuyo resumen esté abierto. SHALL ofrecer "Ver toda la flota" para volver a encuadrarla. Sin posiciones, SHALL mostrar Santiago.

#### Scenario: Mapa movido a mano
- **WHEN** se acerca el mapa a una calle, sin ningún resumen abierto, y llegan posiciones nuevas
- **THEN** el mapa se queda donde estaba

#### Scenario: Ver toda la flota
- **WHEN** se toca "Ver toda la flota"
- **THEN** el mapa muestra todos los vehículos visibles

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

### Requirement: Geocercas en el mapa
El sistema SHALL dibujar en el mapa del administrador las geocercas activas con su nombre. El conductor ve el mapa sin geocercas. Las desactivadas MUST NOT dibujarse.

#### Scenario: Geocerca desactivada
- **WHEN** se desactiva la geocerca "Zona prueba"
- **THEN** deja de verse en el mapa

#### Scenario: Mapa del conductor
- **WHEN** un conductor abre el mapa y existe la geocerca activa "Bodega"
- **THEN** ve su vehículo y no ve "Bodega" ni un error

### Requirement: Mapa base
El sistema SHALL usar un mapa base claro, también con el tema oscuro, sin rotación y con la atribución "© OpenStreetMap contributors" visible.

#### Scenario: Tema oscuro
- **WHEN** el teléfono usa el tema oscuro
- **THEN** los marcadores y las geocercas conservan sus colores y se distinguen sobre el mapa claro

### Requirement: Seguimiento del vehículo seleccionado
Al tocar un marcador, el sistema SHALL dejar ese vehículo en el centro de la zona visible entre el encabezado y la hoja de resumen, sin cambiar el zoom. El mapa SHALL deslizarse hasta él en 500 ms. Mientras la hoja esté abierta, SHALL mantenerlo ahí con cada posición nueva, deslizándose hasta cada una. Al cerrarla MUST NOT seguirlo ni deshacer el movimiento.

#### Scenario: Deslizado
- **WHEN** se toca el marcador de SIM-002 y pasan 100 ms
- **THEN** el mapa aún no tiene centrado a SIM-002, y a los 500 ms sí

#### Scenario: Vehículo que quedaría tapado
- **WHEN** se toca el marcador de SIM-003, situado en la parte baja de la pantalla
- **THEN** SIM-003 queda centrado sobre la hoja de resumen, con el mismo zoom

#### Scenario: Letra grande
- **WHEN** se toca un marcador con el tamaño de letra al 150 %
- **THEN** el vehículo queda centrado sobre la hoja, aunque la hoja sea más alta

#### Scenario: Posición nueva con la hoja abierta
- **WHEN** la hoja de SIM-003 está abierta y llega otra posición suya
- **THEN** el mapa se desliza y SIM-003 queda centrado sobre la hoja

#### Scenario: Cerrar la hoja
- **WHEN** se cierra la hoja de resumen y después llega otra posición
- **THEN** el mapa se queda donde estaba

#### Scenario: Sin conexión en vivo
- **WHEN** la hoja está abierta y se corta la conexión en vivo
- **THEN** el mapa se queda en la última posición conocida, y vuelve a seguirlo al llegar posiciones

### Requirement: Resumen de la flota en el encabezado
El encabezado del mapa SHALL mostrar en lugar del título "Mapa" cuántos vehículos activos con posición se ven en el mapa y cuántos están sin señal, con la forma "N vehículos · M sin señal". Si ninguno está sin señal, SHALL mostrar "N vehículos · todos con señal", o "1 vehículo · con señal". Sin conexión en vivo, SHALL decir "M sin datos" en lugar de "M sin señal". El resumen SHALL actualizarse con el paso del tiempo, sin esperar una posición nueva.

#### Scenario: Un vehículo sin señal
- **WHEN** tres vehículos activos tienen posición y SIM-002 informó hace 7 minutos
- **THEN** el encabezado muestra "3 vehículos · 1 sin señal"

#### Scenario: Todos con señal
- **WHEN** tres vehículos activos tienen posición reciente
- **THEN** el encabezado muestra "3 vehículos · todos con señal"

#### Scenario: Un solo vehículo
- **WHEN** solo SIM-001 se ve en el mapa y está sin señal
- **THEN** el encabezado muestra "1 vehículo · 1 sin señal"

#### Scenario: Un solo vehículo con señal
- **WHEN** solo SIM-001 se ve en el mapa y tiene una posición reciente
- **THEN** el encabezado muestra "1 vehículo · con señal"

#### Scenario: Sin conexión en vivo
- **WHEN** se ven tres vehículos, uno de ellos sin señal, y no hay conexión en vivo
- **THEN** el encabezado muestra "3 vehículos · 1 sin datos"

#### Scenario: Pasa el tiempo
- **WHEN** el encabezado muestra "3 vehículos · todos con señal" y SIM-002 cumple 5 minutos sin una posición nueva
- **THEN** en un máximo de 30 segundos después, el encabezado muestra "3 vehículos · 1 sin señal" sin que nadie lo actualice

#### Scenario: Vehículos que no cuentan
- **WHEN** hay un vehículo desactivado y otro activo sin ninguna posición, además de tres que se ven en el mapa
- **THEN** el encabezado muestra "3 vehículos · todos con señal"

#### Scenario: Sin vehículos en el mapa
- **WHEN** ningún vehículo activo tiene posición
- **THEN** el encabezado muestra "Sin vehículos en el mapa"

### Requirement: Encabezado sin datos de la flota
Mientras no haya datos de la flota, por carga o por error, el encabezado del mapa SHALL mostrar "Mapa" en lugar del resumen, sin afirmar que no hay vehículos.

#### Scenario: Cargando o con error
- **WHEN** los vehículos se están cargando por primera vez o la carga falló
- **THEN** el encabezado muestra "Mapa"
