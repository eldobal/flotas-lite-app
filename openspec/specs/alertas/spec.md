# alertas Specification

## Purpose

Enterarse de lo que requiere atención en la flota, como entradas y salidas de geocercas o excesos de velocidad, y marcar lo que ya se atendió.

## Requirements

### Requirement: Lista de alertas
El sistema SHALL mostrar las alertas de la más reciente a la más antigua, con su mensaje y su fecha, separadas en "Pendientes" y "Todas". SHALL abrir en "Pendientes". SHALL pedir como máximo 500 pendientes y las 100 más recientes, porque el servidor no pagina.

#### Scenario: Ver todas
- **WHEN** se elige "Todas"
- **THEN** se ven también las reconocidas, marcadas con un visto y sin repetir ninguna

#### Scenario: Sin pendientes
- **WHEN** no hay alertas pendientes
- **THEN** se muestra "No hay alertas pendientes."

#### Scenario: Tipo desconocido
- **WHEN** el servidor envía una alerta de un tipo que la app no conoce
- **THEN** la alerta se muestra con su mensaje y un ícono genérico

### Requirement: Alertas en vivo
El sistema SHALL agregar cada alerta a la lista en cuanto llega, sin repetirla ni perder las que llegan durante una carga.

#### Scenario: Alerta durante una carga
- **WHEN** llega una alerta en vivo mientras se carga la lista y la respuesta no la incluye
- **THEN** la alerta aparece en la lista al terminar la carga

### Requirement: Contador de pendientes
El sistema SHALL mostrar al administrador en la sección "Alertas" cuántas pendientes hay cargadas, visible desde las cuatro secciones. SHALL ocultarlo con 0 y mostrar "99+" con más de 99.

#### Scenario: Muchas pendientes
- **WHEN** hay 120 alertas pendientes
- **THEN** el contador muestra "99+"

#### Scenario: Conductor
- **WHEN** el vehículo de un conductor tiene 3 alertas pendientes
- **THEN** la sección "Alertas" no muestra contador, porque no podría vaciarlo

### Requirement: Reconocer una alerta
El sistema SHALL permitir al administrador reconocer una alerta pendiente con un toque. Al conductor SHALL mostrarle "Pendiente" en lugar del botón. Si falla, SHALL mostrar el error y dejarla pendiente.

#### Scenario: Reconocer
- **WHEN** hay 2 pendientes y se toca "Reconocer" en una
- **THEN** sale de "Pendientes" y el contador muestra 1

#### Scenario: Sin conexión
- **WHEN** se toca "Reconocer" sin conexión
- **THEN** se muestra el error y la alerta sigue en "Pendientes"

#### Scenario: Conductor
- **WHEN** un conductor ve una alerta pendiente de su vehículo
- **THEN** la alerta dice "Pendiente", no ofrece "Reconocer" y al tocarla abre el detalle

### Requirement: Ir al vehículo
Al tocar una alerta, el sistema SHALL abrir el detalle del vehículo que la causó.

#### Scenario: Tocar una alerta
- **WHEN** se toca una alerta de SIM-001
- **THEN** se abre el detalle de SIM-001

### Requirement: Alerta de vehículo sin señal
El sistema SHALL mostrar las alertas de vehículo sin señal con un ícono propio, distinto del genérico y del de las otras alertas, y con el mensaje del servidor. Se reconocen y abren el detalle del vehículo como cualquier otra.

#### Scenario: Llega una alerta sin señal
- **WHEN** SIM-001 lleva más de 5 minutos callado y el servidor envía en vivo la alerta "SIM-001 sin señal hace 5 min"
- **THEN** la alerta aparece en "Pendientes" con ese mensaje y el ícono de sin señal, y el contador sube en 1

#### Scenario: Reconocer una alerta sin señal
- **WHEN** se toca "Reconocer" en esa alerta
- **THEN** sale de "Pendientes" y en "Todas" se ve con un visto

#### Scenario: Llega durante un corte
- **WHEN** el servidor crea la alerta mientras la app está sin conexión y luego la conexión vuelve
- **THEN** la alerta aparece en la lista con el ícono de sin señal

### Requirement: Reconocer todas las pendientes cargadas
Con 2 o más pendientes en la lista, el sistema SHALL ofrecer al administrador "Reconocer todas" en "Pendientes". Tras confirmar, SHALL reconocer las que estaban en la lista al tocar el botón, hasta 500 y empezando por las más recientes. MUST NOT reconocer las que llegan después de tocarlo.

#### Scenario: Confirmar
- **WHEN** hay 12 pendientes y se toca "Reconocer todas"
- **THEN** se pregunta "Reconocer 12 alertas" y se avisa que no se puede deshacer

#### Scenario: Cancelar
- **WHEN** se cancela la confirmación
- **THEN** el servidor no recibe nada y las 12 siguen pendientes

#### Scenario: Llega una alerta con la confirmación abierta
- **WHEN** la confirmación dice 12, llega otra alerta en vivo y se confirma
- **THEN** el servidor recibe los 12 ids y la nueva sigue en "Pendientes"

#### Scenario: Más de 500 en la lista
- **WHEN** la lista tiene 503 pendientes, porque llegaron 3 en vivo, y se toca "Reconocer todas"
- **THEN** la confirmación dice "Reconocer 500 alertas" y el servidor recibe los 500 ids más recientes

#### Scenario: Una sola pendiente
- **WHEN** hay 1 pendiente
- **THEN** no se ofrece "Reconocer todas"

#### Scenario: Conductor
- **WHEN** un conductor tiene 12 pendientes
- **THEN** no se ofrece "Reconocer todas"

### Requirement: Resultado de reconocer varias
Al terminar, el sistema SHALL avisar cuántas reconoció y volver a pedir las alertas, porque el servidor puede tener más pendientes. Si el servidor no las reconoce, SHALL mostrar el error y dejarlas pendientes. Mientras espera, SHALL deshabilitar el botón.

#### Scenario: Quedan más en el servidor
- **WHEN** el servidor tiene 1.200 pendientes y se confirman las 500 cargadas
- **THEN** se avisa "500 alertas reconocidas" y "Pendientes" muestra las 500 siguientes, con el botón disponible

#### Scenario: No queda ninguna
- **WHEN** se reconocen las 12 únicas pendientes
- **THEN** se avisa "12 alertas reconocidas", se muestra "No hay alertas pendientes." y el contador desaparece

#### Scenario: Sin conexión
- **WHEN** se confirma sin conexión
- **THEN** se muestra "No se pudo conectar con el servidor. Revisa tu conexión." y todas siguen pendientes

#### Scenario: Error del servidor
- **WHEN** el servidor responde 500
- **THEN** se muestra "El servidor respondió con un error (500)." y todas siguen pendientes

#### Scenario: Falla solo la recarga
- **WHEN** el servidor reconoce las 12 y después falla la recarga de la lista
- **THEN** las 12 quedan reconocidas, y se ve el error de carga con "Reintentar"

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

### Requirement: Hora de la alerta
El sistema SHALL mostrar en cada alerta la hora en que pasó. Si llegó al servidor 5 minutos o más después, SHALL agregar cuándo llegó, porque la lista va por orden de llegada. Si el servidor no informa la hora del hecho, SHALL mostrar la de llegada.

#### Scenario: GPS sin conexión
- **WHEN** un GPS envía a las 14:00 una entrada a una geocerca ocurrida a las 10:00
- **THEN** la alerta muestra las 10:00 y "Llegó a las 14:00"

#### Scenario: En el momento
- **WHEN** una alerta llega 3 segundos después del hecho
- **THEN** muestra solo la hora del hecho

#### Scenario: Servidor anterior
- **WHEN** el servidor no envía la hora del hecho
- **THEN** la alerta muestra la hora de llegada y la lista funciona igual

### Requirement: Reconocimiento de otra persona
Cuando otra persona reconoce una alerta, el sistema SHALL sacarla de "Pendientes" y actualizar el contador en cuanto llega el aviso. Una alerta reconocida MUST NOT volver a verse pendiente por una respuesta anterior.

#### Scenario: Otro administrador la reconoce
- **WHEN** hay 2 pendientes y otro administrador reconoce una
- **THEN** sale de "Pendientes", el contador muestra 1 y en "Todas" se ve con un visto

#### Scenario: Durante una carga
- **WHEN** el aviso llega mientras se carga la lista y la respuesta todavía la trae como pendiente
- **THEN** al terminar la carga la alerta sigue reconocida

#### Scenario: Conductor
- **WHEN** un administrador reconoce una alerta del vehículo de un conductor
- **THEN** en la app del conductor deja de decir "Pendiente"

#### Scenario: Durante un corte
- **WHEN** otra persona la reconoce mientras la app está sin conexión y luego la conexión vuelve
- **THEN** la alerta sale de "Pendientes" sin actualizar a mano
