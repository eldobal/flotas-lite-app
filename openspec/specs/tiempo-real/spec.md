# tiempo-real Specification

## Purpose

Recibir posiciones y alertas del servidor en el momento en que ocurren, y recuperarse sin ayuda cuando se corta la conexión.

## Requirements

### Requirement: Conexión en vivo
Mientras hay una sesión y la app está visible, el sistema SHALL mantener una única conexión en vivo con el servidor y recibir por ella las posiciones de la flota y las alertas.

#### Scenario: Entrar a la app
- **WHEN** se inicia sesión
- **THEN** se abre una conexión en vivo y los vehículos se mueven sin actualizar la pantalla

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
El servidor no reenvía lo que ocurrió durante un corte. Cada vez que la conexión se establece, el sistema SHALL volver a pedir los vehículos, las geocercas, las alertas y el historial que esté abierto.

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
