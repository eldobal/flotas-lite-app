# Spec Delta

## MODIFIED Requirements

### Requirement: Clave del GPS
El servidor entrega cada clave del GPS una sola vez, al crear el vehículo o al generar una nueva. El sistema SHALL mostrarla en un diálogo que solo se cierra con "Ya la guardé" y SHALL permitir copiarla. MUST NOT permitir salir del formulario mientras se espera la respuesta, porque la clave se perdería, y MUST NOT guardarla ni escribirla en registros.

#### Scenario: Copiar la clave
- **WHEN** se crea un vehículo y se toca "Copiar"
- **THEN** la clave queda en el portapapeles y el botón dice "Copiada"

#### Scenario: Volver atrás durante la creación
- **WHEN** se toca "Guardar" y se intenta volver atrás antes de que responda el servidor
- **THEN** la app sigue en el formulario y muestra la clave al llegar la respuesta

#### Scenario: Cerrar el diálogo
- **WHEN** se toca "Ya la guardé" después de crear un vehículo
- **THEN** se vuelve a la lista, que ya incluye el vehículo nuevo

## ADDED Requirements

### Requirement: Generar una clave GPS nueva
Al editar un vehículo, activo o desactivado, el sistema SHALL ofrecer "Generar clave nueva". SHALL pedir confirmación, avisando que la clave anterior deja de funcionar al instante, y mostrar la nueva en el diálogo de la clave. Al cerrarlo, SHALL seguir en el formulario con lo escrito sin guardar.

#### Scenario: Generar y copiar
- **WHEN** se edita SIM-001, se toca "Generar clave nueva" y se confirma
- **THEN** se muestra la clave nueva con "Copiar" y "Ya la guardé"

#### Scenario: Cambios sin guardar
- **WHEN** se cambia el nombre a "Camión 2", se genera una clave y se toca "Ya la guardé"
- **THEN** se sigue en "Editar vehículo" con "Camión 2" escrito, y el nombre guardado no ha cambiado

#### Scenario: Cancelar
- **WHEN** se cancela la confirmación
- **THEN** el servidor no recibe nada y la clave anterior sigue funcionando

#### Scenario: Volver atrás mientras se genera
- **WHEN** se confirma y se intenta volver atrás antes de que responda el servidor
- **THEN** la app sigue en el formulario y muestra la clave al llegar la respuesta

#### Scenario: Crear un vehículo
- **WHEN** se abre "Nuevo vehículo"
- **THEN** no se ofrece "Generar clave nueva"

### Requirement: Fallo al generar la clave
Si el servidor rechaza la petición, el sistema SHALL mostrar su error. Si no llega una respuesta, MUST NOT dar a entender que la clave anterior sigue funcionando: el servidor pudo cambiarla antes del corte.

#### Scenario: Se corta la conexión
- **WHEN** se confirma y la conexión se corta antes de recibir la respuesta
- **THEN** se muestra "No se recibió la clave nueva. La anterior puede haber dejado de funcionar: genera otra." y el botón vuelve a estar disponible

#### Scenario: Error del servidor
- **WHEN** el servidor responde 500
- **THEN** se muestra "El servidor respondió con un error (500)." y no se abre el diálogo de la clave
