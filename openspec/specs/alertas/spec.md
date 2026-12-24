# alertas Specification

## Purpose

Enterarse de lo que requiere atención en la flota, como entradas y salidas de geocercas o excesos de velocidad, y marcar lo que ya se atendió.

## Requirements

### Requirement: Lista de alertas
El sistema SHALL mostrar las alertas de la más reciente a la más antigua, con su mensaje y su fecha, separadas en "Pendientes" y "Todas". SHALL abrir en "Pendientes". SHALL pedir como máximo 500 pendientes y las 100 más recientes, porque el servidor no pagina.

#### Scenario: Ver todas
- **WHEN** se elige "Todas"
- **THEN** se ven también las reconocidas, marcadas con un visto y sin repetir ninguna

#### Scenario: Sin pendientes
- **WHEN** no hay alertas pendientes
- **THEN** se muestra "No hay alertas pendientes."

#### Scenario: Tipo desconocido
- **WHEN** el servidor envía una alerta de un tipo que la app no conoce
- **THEN** la alerta se muestra con su mensaje y un ícono genérico

### Requirement: Alertas en vivo
El sistema SHALL agregar cada alerta a la lista en cuanto llega, sin repetirla ni perder las que llegan durante una carga.

#### Scenario: Alerta durante una carga
- **WHEN** llega una alerta en vivo mientras se carga la lista y la respuesta no la incluye
- **THEN** la alerta aparece en la lista al terminar la carga

### Requirement: Contador de pendientes
El sistema SHALL mostrar en la sección "Alertas" cuántas pendientes hay cargadas, visible desde las cuatro secciones. SHALL ocultarlo con 0 y mostrar "99+" con más de 99.

#### Scenario: Muchas pendientes
- **WHEN** hay 120 alertas pendientes
- **THEN** el contador muestra "99+"

### Requirement: Reconocer una alerta
El sistema SHALL permitir reconocer una alerta pendiente con un toque. Si falla, SHALL mostrar el error y dejarla pendiente.

#### Scenario: Reconocer
- **WHEN** hay 2 pendientes y se toca "Reconocer" en una
- **THEN** sale de "Pendientes" y el contador muestra 1

#### Scenario: Sin conexión
- **WHEN** se toca "Reconocer" sin conexión
- **THEN** se muestra el error y la alerta sigue en "Pendientes"

### Requirement: Ir al vehículo
Al tocar una alerta, el sistema SHALL abrir el detalle del vehículo que la causó.

#### Scenario: Tocar una alerta
- **WHEN** se toca una alerta de SIM-001
- **THEN** se abre el detalle de SIM-001
