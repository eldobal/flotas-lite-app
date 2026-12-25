# Spec Delta

## ADDED Requirements

### Requirement: Reconocer todas las pendientes cargadas
Con 2 o más pendientes en la lista, el sistema SHALL ofrecer "Reconocer todas" en "Pendientes". Tras confirmar, SHALL reconocer las que estaban en la lista al tocar el botón, hasta 500 y empezando por las más recientes. MUST NOT reconocer las que llegan después de tocarlo.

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

### Requirement: Resultado de reconocer varias
Al terminar, el sistema SHALL avisar cuántas reconoció y volver a pedir las alertas, porque el servidor puede tener más pendientes. Si el servidor no las reconoce, SHALL mostrar el error y dejarlas pendientes. Mientras espera, SHALL deshabilitar el botón.

#### Scenario: Quedan más en el servidor
- **WHEN** el servidor tiene 1.200 pendientes y se confirman las 500 cargadas
- **THEN** se avisa "500 alertas reconocidas" y "Pendientes" muestra las 500 siguientes, con el botón disponible

#### Scenario: No queda ninguna
- **WHEN** se reconocen las 12 únicas pendientes
- **THEN** se avisa "12 alertas reconocidas", se muestra "No hay alertas pendientes." y el contador desaparece

#### Scenario: Sin conexión
- **WHEN** se confirma sin conexión
- **THEN** se muestra "No se pudo conectar con el servidor. Revisa tu conexión." y todas siguen pendientes

#### Scenario: Error del servidor
- **WHEN** el servidor responde 500
- **THEN** se muestra "El servidor respondió con un error (500)." y todas siguen pendientes

#### Scenario: Falla solo la recarga
- **WHEN** el servidor reconoce las 12 y después falla la recarga de la lista
- **THEN** las 12 quedan reconocidas, y se ve el error de carga con "Reintentar"
