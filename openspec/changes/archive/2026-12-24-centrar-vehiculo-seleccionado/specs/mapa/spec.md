# Spec Delta

## ADDED Requirements

### Requirement: Seguimiento del vehículo seleccionado
Al tocar un marcador, el sistema SHALL dejar ese vehículo en el centro de la zona visible entre el encabezado y la hoja de resumen, sin cambiar el zoom. El mapa SHALL deslizarse hasta él en 500 ms. Mientras la hoja esté abierta, SHALL mantenerlo ahí con cada posición nueva, deslizándose hasta cada una. Al cerrarla MUST NOT seguirlo ni deshacer el movimiento.

#### Scenario: Deslizado
- **WHEN** se toca el marcador de SIM-002 y pasan 100 ms
- **THEN** el mapa aún no tiene centrado a SIM-002, y a los 500 ms sí

#### Scenario: Vehículo que quedaría tapado
- **WHEN** se toca el marcador de SIM-003, situado en la parte baja de la pantalla
- **THEN** SIM-003 queda centrado sobre la hoja de resumen, con el mismo zoom

#### Scenario: Letra grande
- **WHEN** se toca un marcador con el tamaño de letra al 150 %
- **THEN** el vehículo queda centrado sobre la hoja, aunque la hoja sea más alta

#### Scenario: Posición nueva con la hoja abierta
- **WHEN** la hoja de SIM-003 está abierta y llega otra posición suya
- **THEN** el mapa se desliza y SIM-003 queda centrado sobre la hoja

#### Scenario: Cerrar la hoja
- **WHEN** se cierra la hoja de resumen y después llega otra posición
- **THEN** el mapa se queda donde estaba

#### Scenario: Sin conexión en vivo
- **WHEN** la hoja está abierta y se corta la conexión en vivo
- **THEN** el mapa se queda en la última posición conocida, y vuelve a seguirlo al llegar posiciones

## MODIFIED Requirements

### Requirement: Encuadre de la flota
El sistema SHALL encuadrar la flota cuando pasa de no haber vehículos visibles a haber alguno. Mientras haya alguno visible, MUST NOT mover el mapa por su cuenta, salvo para seguir al vehículo cuyo resumen esté abierto. SHALL ofrecer "Ver toda la flota" para volver a encuadrarla. Sin posiciones, SHALL mostrar Santiago.

#### Scenario: Mapa movido a mano
- **WHEN** se acerca el mapa a una calle, sin ningún resumen abierto, y llegan posiciones nuevas
- **THEN** el mapa se queda donde estaba

#### Scenario: Ver toda la flota
- **WHEN** se toca "Ver toda la flota"
- **THEN** el mapa muestra todos los vehículos visibles
