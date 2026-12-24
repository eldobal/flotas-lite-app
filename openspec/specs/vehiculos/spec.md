# vehiculos Specification

## Purpose

Administrar los vehículos de la flota: verlos, crearlos con la clave de su GPS, editarlos, desactivarlos y revisar por dónde han pasado.

## Requirements

### Requirement: Lista de vehículos
El sistema SHALL listar todos los vehículos, activos y desactivados, con patente, nombre y velocidad actual. La velocidad SHALL actualizarse en vivo y verse en rojo si un vehículo activo supera su límite.

#### Scenario: Vehículo sin posiciones
- **WHEN** un vehículo nunca ha enviado su posición
- **THEN** la lista muestra "Sin posición" en lugar de la velocidad

#### Scenario: Vehículo desactivado
- **WHEN** el vehículo "Furgón" está desactivado
- **THEN** aparece atenuado, con el texto "Furgón · Desactivado"

### Requirement: Crear un vehículo
El sistema SHALL permitir crear un vehículo con patente (de 4 a 10 letras, números o guiones), nombre (de 1 a 100 caracteres) y límite de velocidad mayor que 0, con coma o punto decimal. SHALL revisar estas reglas antes de enviar.

#### Scenario: Datos inválidos
- **WHEN** se toca "Guardar" con la patente "AB", sin nombre y con límite 0
- **THEN** se muestran "Entre 4 y 10 letras, números o guiones", "Escribe un nombre" y "Escribe un número mayor que 0", y no se envía nada

#### Scenario: Límite con coma
- **WHEN** se crea un vehículo con límite "80,5"
- **THEN** el servidor recibe 80.5

#### Scenario: Patente repetida
- **WHEN** el servidor rechaza la patente porque ya existe
- **THEN** se muestra el mensaje del servidor y lo escrito se conserva para corregirlo

### Requirement: Clave del GPS
El servidor entrega la clave del GPS una sola vez, al crear el vehículo. El sistema SHALL mostrarla en un diálogo que solo se cierra con "Ya la guardé" y SHALL permitir copiarla. MUST NOT permitir salir del formulario mientras se espera la respuesta, porque la clave se perdería, y MUST NOT guardarla ni escribirla en registros.

#### Scenario: Copiar la clave
- **WHEN** se crea un vehículo y se toca "Copiar"
- **THEN** la clave queda en el portapapeles y el botón dice "Copiada"

#### Scenario: Volver atrás durante la creación
- **WHEN** se toca "Guardar" y se intenta volver atrás antes de que responda el servidor
- **THEN** la app sigue en el formulario y muestra la clave al llegar la respuesta

#### Scenario: Cerrar el diálogo
- **WHEN** se toca "Ya la guardé"
- **THEN** se vuelve a la lista, que ya incluye el vehículo nuevo

### Requirement: Editar un vehículo
El sistema SHALL permitir cambiar patente, nombre y límite de velocidad con las mismas reglas que al crear, sin cambiar si el vehículo está activo.

#### Scenario: Cambiar el nombre
- **WHEN** se cambia el nombre de un vehículo desactivado y se guarda
- **THEN** la lista y el detalle muestran el nombre nuevo y el vehículo sigue desactivado

### Requirement: Desactivar y reactivar
El sistema SHALL permitir desactivar un vehículo, tras confirmar, y reactivarlo sin confirmar. Los vehículos no se pueden borrar.

#### Scenario: Desactivar
- **WHEN** se toca "Desactivar" en el detalle y se confirma
- **THEN** el vehículo muestra "Desactivado", sale del mapa y el botón pasa a decir "Reactivar"

#### Scenario: Falla la desactivación
- **WHEN** se confirma la desactivación y no hay conexión
- **THEN** se muestra el error y el vehículo sigue activo

### Requirement: Historial de posiciones
El detalle SHALL dibujar en un mapa el recorrido del vehículo con sus últimas 500 posiciones como máximo, y SHALL alargarlo con cada posición en vivo, sin repetir ni aceptar atrasadas.

#### Scenario: Detalle abierto
- **WHEN** el historial cargó 500 posiciones y llegan 22 en vivo
- **THEN** el recorrido pasa por las 22 y se lee "Historial: últimas 522 posiciones"

#### Scenario: Posición durante la carga
- **WHEN** llega una posición en vivo antes de que termine la primera carga
- **THEN** se agrega al terminar la carga, y no se repite si la respuesta ya la traía

#### Scenario: Sin historial
- **WHEN** el vehículo nunca ha enviado posiciones
- **THEN** se muestra "Este vehículo aún no tiene historial."
