# Spec Delta

## MODIFIED Requirements

### Requirement: Sesión guardada en el teléfono
El sistema SHALL guardar los tokens, el rol y el vehículo en el almacenamiento seguro del teléfono (Keychain en iOS, Keystore en Android) y SHALL recuperar la sesión al abrir la app. Si lo guardado no se puede leer, SHALL pedir iniciar sesión.

#### Scenario: Volver a abrir la app
- **WHEN** se cierra la app con una sesión activa y se vuelve a abrir
- **THEN** se abre el mapa sin pedir la contraseña

#### Scenario: Conductor sin red
- **WHEN** un conductor con sesión guardada abre la app sin conexión
- **THEN** ve solo sus tres secciones

#### Scenario: Sesión guardada por una versión anterior
- **WHEN** se actualiza la app y la sesión guardada no tiene rol
- **THEN** la sesión sigue abierta y se muestra como administrador hasta que el servidor informe el rol

### Requirement: Cerrar sesión
El sistema SHALL permitir cerrar sesión, tras confirmar, desde todas las secciones visibles. SHALL borrar los tokens del teléfono aunque no haya conexión, y avisar al servidor si la hay. Una renovación en curso MUST NOT revivir la sesión cerrada.

#### Scenario: Confirmar el cierre
- **WHEN** se toca "Cerrar sesión" y se confirma
- **THEN** se muestra la pantalla de inicio de sesión y el servidor recibe el cierre

#### Scenario: Cerrar sin conexión
- **WHEN** se confirma el cierre sin conexión
- **THEN** se muestra igualmente la pantalla de inicio de sesión y el teléfono queda sin tokens

#### Scenario: Cierre durante una renovación
- **WHEN** se cierra sesión mientras una renovación espera respuesta y después llegan los tokens nuevos
- **THEN** los tokens nuevos se descartan y la sesión sigue cerrada
