# Spec Delta

## MODIFIED Requirements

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
