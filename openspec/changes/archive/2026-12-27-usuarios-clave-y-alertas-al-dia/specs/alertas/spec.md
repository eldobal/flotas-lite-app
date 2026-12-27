# Spec Delta

## ADDED Requirements

### Requirement: Hora de la alerta
El sistema SHALL mostrar en cada alerta la hora en que pasó. Si llegó al servidor 5 minutos o más después, SHALL agregar cuándo llegó, porque la lista va por orden de llegada. Si el servidor no informa la hora del hecho, SHALL mostrar la de llegada.

#### Scenario: GPS sin conexión
- **WHEN** un GPS envía a las 14:00 una entrada a una geocerca ocurrida a las 10:00
- **THEN** la alerta muestra las 10:00 y "Llegó a las 14:00"

#### Scenario: En el momento
- **WHEN** una alerta llega 3 segundos después del hecho
- **THEN** muestra solo la hora del hecho

#### Scenario: Servidor anterior
- **WHEN** el servidor no envía la hora del hecho
- **THEN** la alerta muestra la hora de llegada y la lista funciona igual

### Requirement: Reconocimiento de otra persona
Cuando otra persona reconoce una alerta, el sistema SHALL sacarla de "Pendientes" y actualizar el contador en cuanto llega el aviso. Una alerta reconocida MUST NOT volver a verse pendiente por una respuesta anterior.

#### Scenario: Otro administrador la reconoce
- **WHEN** hay 2 pendientes y otro administrador reconoce una
- **THEN** sale de "Pendientes", el contador muestra 1 y en "Todas" se ve con un visto

#### Scenario: Durante una carga
- **WHEN** el aviso llega mientras se carga la lista y la respuesta todavía la trae como pendiente
- **THEN** al terminar la carga la alerta sigue reconocida

#### Scenario: Conductor
- **WHEN** un administrador reconoce una alerta del vehículo de un conductor
- **THEN** en la app del conductor deja de decir "Pendiente"

#### Scenario: Durante un corte
- **WHEN** otra persona la reconoce mientras la app está sin conexión y luego la conexión vuelve
- **THEN** la alerta sale de "Pendientes" sin actualizar a mano
