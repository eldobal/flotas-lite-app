# Spec Delta

## ADDED Requirements

### Requirement: Cambiar la clave propia
El sistema SHALL ofrecer a administradores y conductores "Cambiar clave" en el menú "Cuenta". SHALL pedir la clave actual, la nueva y repetir la nueva. La nueva SHALL tener al menos 12 caracteres y no pasar de 72 bytes. Al lograrlo SHALL cerrar la sesión del teléfono, porque el servidor cierra todas.

#### Scenario: Cambio correcto
- **WHEN** se escriben la clave actual correcta y una nueva válida, y se toca "Guardar"
- **THEN** se muestra la pantalla de inicio de sesión con "Clave cambiada. Entra con la nueva."

#### Scenario: Clave actual equivocada
- **WHEN** el servidor responde que la clave actual no es correcta
- **THEN** se marca ese campo con "no es tu clave actual" y la sesión sigue abierta

#### Scenario: Las nuevas no coinciden
- **WHEN** la repetición es distinta
- **THEN** se muestra "Las claves no coinciden" y no se envía nada

#### Scenario: Demasiados intentos
- **WHEN** el servidor responde 429
- **THEN** se muestra su mensaje y la sesión sigue abierta

#### Scenario: Sin conexión
- **WHEN** se toca "Guardar" sin conexión
- **THEN** se muestra "No se pudo conectar con el servidor. Revisa tu conexión." y la sesión sigue abierta

## MODIFIED Requirements

### Requirement: Cerrar sesión
El sistema SHALL permitir cerrar sesión, tras confirmar, desde el menú "Cuenta", disponible en todas las secciones visibles. SHALL borrar los tokens del teléfono aunque no haya conexión, y avisar al servidor si la hay. Una renovación en curso MUST NOT revivir la sesión cerrada.

#### Scenario: Confirmar el cierre
- **WHEN** se abre "Cuenta", se toca "Cerrar sesión" y se confirma
- **THEN** se muestra la pantalla de inicio de sesión y el servidor recibe el cierre

#### Scenario: Cerrar sin conexión
- **WHEN** se confirma el cierre sin conexión
- **THEN** se muestra igualmente la pantalla de inicio de sesión y el teléfono queda sin tokens

#### Scenario: Cierre durante una renovación
- **WHEN** se cierra sesión mientras una renovación espera respuesta y después llegan los tokens nuevos
- **THEN** los tokens nuevos se descartan y la sesión sigue cerrada
