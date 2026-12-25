# Spec Delta

## MODIFIED Requirements

### Requirement: Crear un vehículo
El sistema SHALL permitir crear un vehículo con patente (de 4 a 10 letras, números o guiones), nombre (de 1 a 100 caracteres) y límite de velocidad mayor que 0 y de hasta 400 km/h, con coma o punto decimal. SHALL revisar estas reglas antes de enviar.

#### Scenario: Datos inválidos
- **WHEN** se toca "Guardar" con la patente "AB", sin nombre y con límite 0
- **THEN** se muestran "Entre 4 y 10 letras, números o guiones", "Escribe un nombre" y "Escribe un número mayor que 0", y no se envía nada

#### Scenario: Límite demasiado alto
- **WHEN** se toca "Guardar" con el límite "400,5", al crear o al editar un vehículo
- **THEN** se muestra "Máximo 400 km/h" en el campo del límite y no se envía nada

#### Scenario: Límite justo en el máximo
- **WHEN** se crea un vehículo con límite "400"
- **THEN** el servidor recibe 400 y el vehículo se crea

#### Scenario: Límite con coma
- **WHEN** se crea un vehículo con límite "80,5"
- **THEN** el servidor recibe 80.5

#### Scenario: Patente repetida
- **WHEN** el servidor rechaza la patente porque ya existe
- **THEN** se muestra el mensaje del servidor y lo escrito se conserva para corregirlo
