# Spec Delta

## ADDED Requirements

### Requirement: Avisar que puede haber más pendientes
Cuando la última carga trajo 500 pendientes, el máximo del servidor, el sistema SHALL mostrar en "Pendientes" el texto "Se muestran las 500 pendientes más recientes. Puede haber más." SHALL mantenerlo hasta que una carga traiga menos de 500.

#### Scenario: Más pendientes de las que se muestran
- **WHEN** el servidor tiene 1.200 pendientes y se abre "Alertas"
- **THEN** se ve el aviso sobre la lista, sin tener que desplazarla

#### Scenario: Pocas pendientes
- **WHEN** el servidor tiene 12 pendientes
- **THEN** no se ve el aviso

#### Scenario: Reconocer una
- **WHEN** se ve el aviso y se reconoce 1 alerta
- **THEN** el aviso sigue visible

#### Scenario: Ya no quedan más
- **WHEN** había 700 pendientes, se reconocen las 500 mostradas y la lista se recarga con las 200 restantes
- **THEN** el aviso desaparece

#### Scenario: Falla la recarga
- **WHEN** se ve el aviso y una actualización falla porque no hay conexión
- **THEN** el aviso sigue visible junto al error y "Reintentar"

#### Scenario: Pestaña Todas
- **WHEN** se elige "Todas"
- **THEN** no se ve el aviso
