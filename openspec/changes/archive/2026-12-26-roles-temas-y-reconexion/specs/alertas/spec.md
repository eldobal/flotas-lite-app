# Spec Delta

## MODIFIED Requirements

### Requirement: Contador de pendientes
El sistema SHALL mostrar al administrador en la sección "Alertas" cuántas pendientes hay cargadas, visible desde las cuatro secciones. SHALL ocultarlo con 0 y mostrar "99+" con más de 99.

#### Scenario: Muchas pendientes
- **WHEN** hay 120 alertas pendientes
- **THEN** el contador muestra "99+"

#### Scenario: Conductor
- **WHEN** el vehículo de un conductor tiene 3 alertas pendientes
- **THEN** la sección "Alertas" no muestra contador, porque no podría vaciarlo

### Requirement: Reconocer una alerta
El sistema SHALL permitir al administrador reconocer una alerta pendiente con un toque. Al conductor SHALL mostrarle "Pendiente" en lugar del botón. Si falla, SHALL mostrar el error y dejarla pendiente.

#### Scenario: Reconocer
- **WHEN** hay 2 pendientes y se toca "Reconocer" en una
- **THEN** sale de "Pendientes" y el contador muestra 1

#### Scenario: Sin conexión
- **WHEN** se toca "Reconocer" sin conexión
- **THEN** se muestra el error y la alerta sigue en "Pendientes"

#### Scenario: Conductor
- **WHEN** un conductor ve una alerta pendiente de su vehículo
- **THEN** la alerta dice "Pendiente", no ofrece "Reconocer" y al tocarla abre el detalle

### Requirement: Reconocer todas las pendientes cargadas
Con 2 o más pendientes en la lista, el sistema SHALL ofrecer al administrador "Reconocer todas" en "Pendientes". Tras confirmar, SHALL reconocer las que estaban en la lista al tocar el botón, hasta 500 y empezando por las más recientes. MUST NOT reconocer las que llegan después de tocarlo.

#### Scenario: Confirmar
- **WHEN** hay 12 pendientes y se toca "Reconocer todas"
- **THEN** se pregunta "Reconocer 12 alertas" y se avisa que no se puede deshacer

#### Scenario: Cancelar
- **WHEN** se cancela la confirmación
- **THEN** el servidor no recibe nada y las 12 siguen pendientes

#### Scenario: Llega una alerta con la confirmación abierta
- **WHEN** la confirmación dice 12, llega otra alerta en vivo y se confirma
- **THEN** el servidor recibe los 12 ids y la nueva sigue en "Pendientes"

#### Scenario: Más de 500 en la lista
- **WHEN** la lista tiene 503 pendientes, porque llegaron 3 en vivo, y se toca "Reconocer todas"
- **THEN** la confirmación dice "Reconocer 500 alertas" y el servidor recibe los 500 ids más recientes

#### Scenario: Una sola pendiente
- **WHEN** hay 1 pendiente
- **THEN** no se ofrece "Reconocer todas"

#### Scenario: Conductor
- **WHEN** un conductor tiene 12 pendientes
- **THEN** no se ofrece "Reconocer todas"
