# sesion Specification

## Purpose

Entrar con una cuenta del backend y seguir dentro sin repetir la contraseña, hasta cerrar sesión o hasta que el servidor la dé por terminada.

## Requirements

### Requirement: Iniciar sesión
El sistema SHALL permitir entrar con correo y contraseña, y SHALL llevar al mapa al lograrlo. Antes de enviar nada, SHALL revisar que el correo contenga "@" y que la contraseña no esté vacía.

#### Scenario: Datos correctos
- **WHEN** se escriben un correo y una contraseña válidos y se toca "Iniciar sesión"
- **THEN** se abre el mapa

#### Scenario: Credenciales rechazadas
- **WHEN** el servidor rechaza el correo o la contraseña
- **THEN** se muestra el mensaje del servidor y se sigue en la pantalla de inicio de sesión

#### Scenario: Campos sin completar
- **WHEN** se toca "Iniciar sesión" con los dos campos vacíos
- **THEN** se muestran "Escribe tu correo" y "Escribe tu contraseña", y no se envía nada

### Requirement: Pantallas protegidas
El sistema SHALL mostrar solo la pantalla de inicio de sesión mientras no haya una sesión, y SHALL volver a ella cuando la sesión termina.

#### Scenario: Abrir sin sesión
- **WHEN** se abre la app sin una sesión guardada
- **THEN** se muestra la pantalla de inicio de sesión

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

### Requirement: Renovación automática
Cuando el servidor responde 401 a una petición, el sistema SHALL renovar los tokens y repetir esa petición una sola vez, sin intervención de la persona.

#### Scenario: Token vencido
- **WHEN** el token venció y se pide la lista de vehículos
- **THEN** la app renueva los tokens, repite la petición y muestra la lista

#### Scenario: Segundo rechazo
- **WHEN** la petición repetida también recibe 401
- **THEN** se informa el error y no se vuelve a renovar por esa petición

### Requirement: Una sola renovación a la vez
El sistema MUST NOT enviar dos veces el mismo refresh token mientras hay una renovación en curso: el servidor cierra la sesión completa si recibe uno usado hace más de 30 segundos. Las peticiones HTTP y la conexión en vivo SHALL esperar la misma renovación.

#### Scenario: Varias peticiones rechazadas juntas
- **WHEN** tres peticiones reciben 401 al mismo tiempo
- **THEN** el servidor recibe una sola renovación y las tres peticiones se repiten con el token nuevo

### Requirement: Fin de la sesión
El sistema SHALL borrar la sesión guardada cuando el servidor responde 401 a la renovación. Ante cualquier otro fallo de la renovación SHALL conservarla para reintentar después.

#### Scenario: El servidor rechaza la renovación
- **WHEN** la renovación recibe 401
- **THEN** se borra la sesión y se muestra la pantalla de inicio de sesión

#### Scenario: Sin red al renovar
- **WHEN** la renovación falla porque no hay conexión
- **THEN** la sesión se conserva y la siguiente petición puede volver a intentarlo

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

### Requirement: Datos separados por sesión
El sistema SHALL descartar de la memoria los vehículos, las geocercas y las alertas al terminar la sesión.

#### Scenario: Entrar con otra cuenta
- **WHEN** se cierra la sesión de una cuenta y se entra con otra
- **THEN** los datos se piden de nuevo y no se ve nada de la cuenta anterior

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
