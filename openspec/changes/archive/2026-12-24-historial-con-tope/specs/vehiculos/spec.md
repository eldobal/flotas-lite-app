# Spec Delta

## MODIFIED Requirements

### Requirement: Historial de posiciones
El detalle SHALL dibujar en un mapa el recorrido del vehículo con sus últimas 500 posiciones como máximo, y SHALL alargarlo con cada posición en vivo, sin repetir ni aceptar atrasadas. Al pasar de 500, SHALL quitar las más antiguas.

#### Scenario: Detalle abierto
- **WHEN** el historial cargó 500 posiciones y llegan 22 en vivo
- **THEN** el recorrido pasa por las 22, ya no incluye las 22 más antiguas y se lee "Historial: últimas 500 posiciones"

#### Scenario: Menos de 500
- **WHEN** el historial cargó 30 posiciones y llegan 2 en vivo
- **THEN** se lee "Historial: últimas 32 posiciones"

#### Scenario: Una sola posición
- **WHEN** el vehículo ha enviado 1 posición
- **THEN** se lee "Historial: última posición"

#### Scenario: Posición durante la carga
- **WHEN** llega una posición en vivo antes de que termine la primera carga
- **THEN** se agrega al terminar la carga, y no se repite si la respuesta ya la traía

#### Scenario: Sin historial
- **WHEN** el vehículo nunca ha enviado posiciones
- **THEN** se muestra "Este vehículo aún no tiene historial."
