# Spec Delta

## ADDED Requirements

### Requirement: Resumen de la flota en el encabezado
El encabezado del mapa SHALL mostrar en lugar del título "Mapa" cuántos vehículos activos con posición se ven en el mapa y cuántos están sin señal, con la forma "N vehículos · M sin señal". Si ninguno está sin señal, SHALL mostrar "N vehículos · todos con señal", o "1 vehículo · con señal". Sin conexión en vivo, SHALL decir "M sin datos" en lugar de "M sin señal". El resumen SHALL actualizarse con el paso del tiempo, sin esperar una posición nueva.

#### Scenario: Un vehículo sin señal
- **WHEN** tres vehículos activos tienen posición y SIM-002 informó hace 7 minutos
- **THEN** el encabezado muestra "3 vehículos · 1 sin señal"

#### Scenario: Todos con señal
- **WHEN** tres vehículos activos tienen posición reciente
- **THEN** el encabezado muestra "3 vehículos · todos con señal"

#### Scenario: Un solo vehículo
- **WHEN** solo SIM-001 se ve en el mapa y está sin señal
- **THEN** el encabezado muestra "1 vehículo · 1 sin señal"

#### Scenario: Un solo vehículo con señal
- **WHEN** solo SIM-001 se ve en el mapa y tiene una posición reciente
- **THEN** el encabezado muestra "1 vehículo · con señal"

#### Scenario: Sin conexión en vivo
- **WHEN** se ven tres vehículos, uno de ellos sin señal, y no hay conexión en vivo
- **THEN** el encabezado muestra "3 vehículos · 1 sin datos"

#### Scenario: Pasa el tiempo
- **WHEN** el encabezado muestra "3 vehículos · todos con señal" y SIM-002 cumple 5 minutos sin una posición nueva
- **THEN** en un máximo de 30 segundos después, el encabezado muestra "3 vehículos · 1 sin señal" sin que nadie lo actualice

#### Scenario: Vehículos que no cuentan
- **WHEN** hay un vehículo desactivado y otro activo sin ninguna posición, además de tres que se ven en el mapa
- **THEN** el encabezado muestra "3 vehículos · todos con señal"

#### Scenario: Sin vehículos en el mapa
- **WHEN** ningún vehículo activo tiene posición
- **THEN** el encabezado muestra "Sin vehículos en el mapa"

### Requirement: Encabezado sin datos de la flota
Mientras no haya datos de la flota, por carga o por error, el encabezado del mapa SHALL mostrar "Mapa" en lugar del resumen, sin afirmar que no hay vehículos.

#### Scenario: Cargando o con error
- **WHEN** los vehículos se están cargando por primera vez o la carga falló
- **THEN** el encabezado muestra "Mapa"
