# usuarios Specification

## Purpose

Que un administrador dé acceso a la app a otras personas, decida qué puede ver cada una y se lo quite cuando corresponda, sin salir de la app.

## Requirements

### Requirement: Lista de usuarios
El sistema SHALL mostrar al administrador todos los usuarios por nombre, con su correo, su rol y, si es conductor, la patente de su vehículo o "Sin vehículo". Los desactivados SHALL verse atenuados y con "Desactivado".

#### Scenario: Abrir la lista
- **WHEN** un administrador abre "Cuenta" y toca "Usuarios"
- **THEN** ve a "Ana Pérez", "ana@ejemplo.cl" y "Conductor · SIM-001"

#### Scenario: Sin conexión
- **WHEN** se abre la lista sin conexión
- **THEN** se muestran "No se pudo conectar con el servidor. Revisa tu conexión." y "Reintentar"

### Requirement: Crear un usuario
El sistema SHALL pedir correo, nombre, clave y rol, y para un conductor SHALL ofrecer un vehículo opcional entre los activos. Antes de enviar, SHALL revisar que el correo contenga "@", que el nombre no esté vacío y que la clave tenga al menos 12 caracteres y no pase de 72 bytes. El rol inicial SHALL ser "Conductor".

#### Scenario: Conductor con vehículo
- **WHEN** se completan los datos con el rol "Conductor", el vehículo SIM-001 y se toca "Guardar"
- **THEN** el servidor recibe `DRIVER` y el id de SIM-001, y la persona aparece en la lista

#### Scenario: Administrador
- **WHEN** se elige el rol "Administrador"
- **THEN** no se ofrece vehículo y el servidor no recibe ninguno, aunque antes se hubiera elegido

#### Scenario: Clave corta
- **WHEN** se escribe una clave de 11 caracteres y se toca "Guardar"
- **THEN** se muestra "Usa al menos 12 caracteres" y no se envía nada

#### Scenario: Correo repetido
- **WHEN** el servidor responde que ya existe un usuario con ese correo
- **THEN** se muestra su mensaje y el formulario conserva lo escrito

#### Scenario: Sin conexión
- **WHEN** se toca "Guardar" sin conexión
- **THEN** se muestra "No se pudo conectar con el servidor. Revisa tu conexión." y el formulario conserva lo escrito

### Requirement: Editar un usuario
El sistema SHALL permitir cambiar el nombre, el rol y el vehículo, y SHALL mostrar el correo sin poder editarlo. Si el vehículo asignado está desactivado, SHALL seguir mostrándolo como elegido.

#### Scenario: Cambiar el vehículo
- **WHEN** se cambia el vehículo de un conductor de SIM-001 a SIM-002 y se guarda
- **THEN** la lista muestra "Conductor · SIM-002"

#### Scenario: Quitarse el rol
- **WHEN** un administrador intenta pasarse a conductor
- **THEN** se muestra el mensaje del servidor "No puedes quitarte el rol de administrador ni desactivar tu propia cuenta" y nada cambia

### Requirement: Desactivar y reactivar
El sistema SHALL permitir desactivar una cuenta tras confirmar, y reactivarla sin confirmar.

#### Scenario: Desactivar
- **WHEN** se toca "Desactivar" en Ana Pérez
- **THEN** se pregunta "Desactivar a Ana Pérez" y se avisa que se cerrarán sus sesiones y no podrá entrar

#### Scenario: Cancelar
- **WHEN** se cancela la confirmación
- **THEN** el servidor no recibe nada

#### Scenario: Reactivar
- **WHEN** se toca "Reactivar" en una cuenta desactivada
- **THEN** deja de verse atenuada

### Requirement: Restablecer la clave de otra persona
El sistema SHALL permitir escribir una clave nueva para otra cuenta, con las mismas reglas que al crearla, y SHALL avisar que se cerrarán sus sesiones.

#### Scenario: Restablecer
- **WHEN** se escribe una clave válida para Ana Pérez y se confirma
- **THEN** se avisa "Clave cambiada. Entrégasela a Ana Pérez."

#### Scenario: Cuenta propia
- **WHEN** el servidor rechaza el cambio porque es la cuenta propia
- **THEN** se muestra "Para cambiar tu propia clave, usa «Cambiar clave» en el menú Cuenta."

#### Scenario: Error del servidor
- **WHEN** el servidor responde 500
- **THEN** se muestra "El servidor respondió con un error (500)." y se puede reintentar
