# tiempo-real Specification

## Purpose

Recibir posiciones y alertas del servidor en el momento en que ocurren, y recuperarse sin ayuda cuando se corta la conexión.

## Requirements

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

### Requirement: Segundo plano
El sistema SHALL cerrar la conexión en vivo cuando la app pasa a segundo plano y abrirla de nuevo al volver.

#### Scenario: Salir y volver
- **WHEN** la app pasa a segundo plano y después vuelve a primer plano
- **THEN** el servidor ve 0 conexiones mientras está oculta y 1 al volver

### Requirement: Aviso y reintento
Si la conexión en vivo se corta, el sistema SHALL reintentar sin intervención hasta recuperarla, y mientras tanto SHALL mostrar "Sin conexión en vivo. Reintentando…" sobre la barra de secciones. El detalle, los formularios y el editor de geocercas no tienen esa barra y no muestran el aviso.

#### Scenario: El servidor se detiene
- **WHEN** el servidor se detiene con la app abierta en el mapa
- **THEN** aparece "Sin conexión en vivo. Reintentando…" y los últimos datos siguen en pantalla

#### Scenario: El servidor vuelve
- **WHEN** el servidor vuelve a estar disponible
- **THEN** la conexión se recupera sola y el aviso desaparece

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

### Requirement: Token vigente al conectar
Antes de cada conexión, el sistema SHALL renovar el token si le queda menos de 1 minuto de vigencia o si el servidor rechazó el anterior. Un fallo de esa renovación MUST NOT detener los reintentos.

#### Scenario: Token por vencer
- **WHEN** la app se conecta y al token le quedan 30 segundos
- **THEN** se renueva y la conexión usa el token nuevo

#### Scenario: Token rechazado antes de vencer
- **WHEN** el servidor cambia su clave de firma y rechaza un token que todavía no vence
- **THEN** el siguiente intento renueva el token y se conecta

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
