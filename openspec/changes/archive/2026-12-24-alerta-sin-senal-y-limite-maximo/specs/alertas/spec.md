# Spec Delta

## ADDED Requirements

### Requirement: Alerta de vehículo sin señal
El sistema SHALL mostrar las alertas de vehículo sin señal con un ícono propio, distinto del genérico y del de las otras alertas, y con el mensaje del servidor. Se reconocen y abren el detalle del vehículo como cualquier otra.

#### Scenario: Llega una alerta sin señal
- **WHEN** SIM-001 lleva más de 5 minutos callado y el servidor envía en vivo la alerta "SIM-001 sin señal hace 5 min"
- **THEN** la alerta aparece en "Pendientes" con ese mensaje y el ícono de sin señal, y el contador sube en 1

#### Scenario: Reconocer una alerta sin señal
- **WHEN** se toca "Reconocer" en esa alerta
- **THEN** sale de "Pendientes" y en "Todas" se ve con un visto

#### Scenario: Llega durante un corte
- **WHEN** el servidor crea la alerta mientras la app está sin conexión y luego la conexión vuelve
- **THEN** la alerta aparece en la lista con el ícono de sin señal
