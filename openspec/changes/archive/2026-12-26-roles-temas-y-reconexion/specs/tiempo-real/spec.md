# Spec Delta

## ADDED Requirements

### Requirement: Acceso vigente en cada conexión
En cada conexión, el sistema SHALL preguntar al servidor el rol y el vehículo después de conectar y antes de escuchar. Si no logra saberlos, MUST NOT escuchar con los anteriores: SHALL mostrar "Sin conexión en vivo. Reintentando…" y volver a preguntar cada 5 segundos.

#### Scenario: Cambio mientras no había conexión
- **WHEN** el vehículo de un conductor cambia del 7 al 9 durante un corte y la conexión vuelve
- **THEN** el servidor recibe suscripciones solo al vehículo 9

#### Scenario: Error del servidor al preguntar
- **WHEN** la conexión se establece y la consulta del acceso responde 500 dos veces y después 200
- **THEN** se ve el aviso, no hay suscripciones hasta la tercera respuesta, y entonces el aviso desaparece

#### Scenario: Sin respuesta al preguntar
- **WHEN** la conexión se establece y la consulta del acceso falla por la red
- **THEN** se ve el aviso, los últimos datos siguen en pantalla y se vuelve a preguntar a los 5 segundos

#### Scenario: Respuesta de una conexión que ya se cortó
- **WHEN** la conexión se corta antes de que llegue el acceso, se establece otra y entonces llegan las dos respuestas
- **THEN** el servidor recibe una sola suscripción por tema, en la conexión nueva

### Requirement: Reconectar sin gastar la sesión
Un corte de la conexión en vivo MUST NOT provocar por sí solo una renovación de los tokens.

#### Scenario: Mala señal
- **WHEN** la conexión se corta y se recupera 5 veces seguidas y al token le quedan 10 minutos
- **THEN** el servidor no recibe ninguna renovación

#### Scenario: El servidor cierra por un cambio de acceso
- **WHEN** el servidor cierra la conexión porque cambió el vehículo del conductor
- **THEN** la app se conecta otra vez con el mismo token y pregunta su acceso

#### Scenario: Cuenta desactivada
- **WHEN** un administrador desactiva la cuenta con la app abierta
- **THEN** la conexión se cierra, el servidor rechaza el token y la renovación, y se muestra la pantalla de inicio de sesión

## MODIFIED Requirements

### Requirement: Conexión en vivo
Mientras hay una sesión y la app está visible, el sistema SHALL mantener una única conexión en vivo con el servidor y recibir por ella las posiciones y las alertas que le corresponden: toda la flota para un administrador, solo su vehículo para un conductor. Sin vehículo asignado, SHALL mantenerla abierta sin escuchar nada, para enterarse cuando le asignen uno.

#### Scenario: Entrar a la app
- **WHEN** se inicia sesión
- **THEN** se abre una conexión en vivo y los vehículos se mueven sin actualizar la pantalla

#### Scenario: Conductor con vehículo
- **WHEN** entra un conductor con el vehículo 7
- **THEN** el servidor recibe suscripciones solo a `/topic/vehicles/7/positions` y `/topic/vehicles/7/alerts`

#### Scenario: Conductor sin vehículo
- **WHEN** entra un conductor sin vehículo
- **THEN** el servidor ve 1 conexión y ninguna suscripción

#### Scenario: Cerrar sesión
- **WHEN** se cierra sesión
- **THEN** se cierra la conexión en vivo

### Requirement: Recuperar lo perdido
El servidor no reenvía lo que ocurrió durante un corte. Cada vez que la conexión se establece, el sistema SHALL volver a pedir los vehículos, las alertas y el historial que esté abierto y, si es administrador, las geocercas.

#### Scenario: Alerta durante un corte
- **WHEN** se genera una alerta mientras la app está sin conexión y luego la conexión vuelve
- **THEN** la alerta aparece en la lista sin actualizarla a mano

#### Scenario: Geocerca cambiada durante un corte
- **WHEN** otra persona cambia el borde de una geocerca mientras la app está en segundo plano y luego se vuelve a la app
- **THEN** el mapa muestra el borde nuevo sin actualizar a mano

#### Scenario: Corte con el editor abierto
- **WHEN** la conexión vuelve mientras se dibuja una geocerca
- **THEN** el dibujo en curso no cambia
