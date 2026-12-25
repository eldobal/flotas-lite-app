# Spec Delta

## MODIFIED Requirements

### Requirement: Lista de vehículos
El sistema SHALL listar todos los vehículos, activos y desactivados, con patente, nombre y velocidad actual. La velocidad SHALL actualizarse en vivo y verse en rojo si un vehículo activo supera su límite. Un vehículo activo sin señal reciente SHALL mostrar su tiempo sin señal en lugar de la velocidad, sin barra, según el requisito "Tiempo sin señal".

#### Scenario: Vehículo sin posiciones
- **WHEN** un vehículo nunca ha enviado su posición
- **THEN** la lista muestra "Sin posición" en lugar de la velocidad

#### Scenario: Vehículo desactivado
- **WHEN** el vehículo "Furgón" está desactivado
- **THEN** aparece atenuado, con el texto "Furgón · Desactivado"

#### Scenario: Sin señal hace más de 5 minutos
- **WHEN** SIM-002 informó hace 12 minutos a 50 km/h
- **THEN** la tarjeta muestra "Sin señal hace 12 min" en lugar de "50 km/h", y no muestra la barra

#### Scenario: Falla la actualización de la lista
- **WHEN** la lista ya mostraba a SIM-002 sin señal y al actualizarla falla la conexión
- **THEN** la tarjeta sigue mostrando "Sin señal hace" con el tiempo al día, junto al error

#### Scenario: Volver de segundo plano
- **WHEN** la app estuvo oculta una hora, el GPS de SIM-001 calló 20 minutos antes de volver y la lista se recarga
- **THEN** la tarjeta muestra "Sin señal hace 20 min" en cuanto llega la respuesta, sin esperar 30 s

#### Scenario: Desactivado y sin señal
- **WHEN** el vehículo "Furgón" está desactivado y su última posición tiene 20 minutos
- **THEN** muestra "Furgón · Desactivado" y no muestra ningún aviso de sin señal

## ADDED Requirements

### Requirement: Tiempo sin señal
Un vehículo activo con posición se considera sin señal cuando su última posición tiene más de 5 minutos. El aviso SHALL decir "Sin señal hace" seguido del tiempo, o "Sin datos desde hace" si no hay conexión en vivo, porque la app no puede saber si el GPS sigue enviando. El tiempo SHALL estar en minutos hasta 59 min, en horas desde 1 h hasta 23 h, y en días desde 24 h, sin redondear hacia arriba.

#### Scenario: Sin señal de horas
- **WHEN** SIM-002 informó hace 3 horas y 10 minutos
- **THEN** la tarjeta muestra "Sin señal hace 3 h"

#### Scenario: Sin señal de días
- **WHEN** SIM-002 informó hace 49 horas
- **THEN** la tarjeta muestra "Sin señal hace 2 días", y "Sin señal hace 1 día" a las 24 horas

#### Scenario: Cambio de unidad sin redondear
- **WHEN** la última posición de SIM-002 tiene 59 minutos y 59 segundos, y después 60 minutos
- **THEN** la tarjeta muestra "Sin señal hace 59 min" y luego "Sin señal hace 1 h"

#### Scenario: Justo en el umbral
- **WHEN** la última posición de SIM-002 tiene exactamente 5 minutos
- **THEN** la tarjeta muestra su velocidad y su barra, como antes

#### Scenario: Pasa el tiempo sin posiciones nuevas
- **WHEN** la lista está abierta, SIM-001 informó a las 10:00:00 y no llega nada más
- **THEN** antes de las 10:05:31 la tarjeta cambia a "Sin señal hace 5 min" sin que nadie la actualice

#### Scenario: Sin conexión en vivo
- **WHEN** no hay conexión en vivo y la última posición de SIM-001 tiene 9 minutos
- **THEN** la tarjeta muestra "Sin datos desde hace 9 min"
