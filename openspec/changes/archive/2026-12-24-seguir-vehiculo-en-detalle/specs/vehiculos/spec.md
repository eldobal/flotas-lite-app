# Spec Delta

## ADDED Requirements

### Requirement: Seguir al vehículo en el detalle
Al tocar el marcador del vehículo en el mapa del detalle, el sistema SHALL acercar el mapa un nivel de zoom, sin pasar de 17, y centrar el vehículo deslizándose en 500 ms. SHALL seguirlo con cada posición nueva hasta que el mapa se mueva a mano. Sin haber tocado el marcador, MUST NOT mover el mapa.

#### Scenario: Tocar el marcador
- **WHEN** el mapa del detalle está en zoom 14 y se toca el marcador de SIM-003
- **THEN** en 500 ms SIM-003 queda en el centro del mapa, con zoom 15

#### Scenario: Posición nueva mientras lo sigue
- **WHEN** se está siguiendo a SIM-003 y llega otra posición suya
- **THEN** el mapa se desliza hasta dejarlo en el centro, sin cambiar el zoom

#### Scenario: Tocar de nuevo mientras lo sigue
- **WHEN** se está siguiendo a SIM-003 y se toca otra vez su marcador
- **THEN** el zoom no cambia

#### Scenario: Mover el mapa a mano
- **WHEN** se está siguiendo a SIM-003 y se arrastra el mapa
- **THEN** las posiciones siguientes ya no mueven el mapa

#### Scenario: Retomar tras mover el mapa
- **WHEN** se ha movido el mapa a mano, aunque siga deslizándose por inercia, y se toca otra vez el marcador
- **THEN** el mapa se acerca un nivel, centra a SIM-003 y vuelve a seguirlo

#### Scenario: Sin tocar el marcador
- **WHEN** el detalle está abierto, no se ha tocado el marcador y llega una posición nueva
- **THEN** el recorrido se alarga y el mapa se queda donde estaba

#### Scenario: Sin conexión en vivo
- **WHEN** se está siguiendo a SIM-003 y se corta la conexión en vivo
- **THEN** el mapa se queda en la última posición conocida y vuelve a seguirlo al reconectar
