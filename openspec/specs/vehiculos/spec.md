# vehiculos Specification

## Purpose

Administrar los vehículos de la flota: verlos, crearlos con la clave de su GPS, editarlos, desactivarlos y revisar por dónde han pasado.

## Requirements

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

### Requirement: Editar un vehículo
El sistema SHALL permitir cambiar patente, nombre y límite de velocidad con las mismas reglas que al crear, sin cambiar si el vehículo está activo.

#### Scenario: Cambiar el nombre
- **WHEN** se cambia el nombre de un vehículo desactivado y se guarda
- **THEN** la lista y el detalle muestran el nombre nuevo y el vehículo sigue desactivado

#### Scenario: Otra persona lo desactivó
- **WHEN** otra persona desactiva un vehículo y después se le cambia el nombre en un teléfono que aún lo muestra activo
- **THEN** el servidor recibe el nombre nuevo y el vehículo sigue desactivado

### Requirement: Desactivar y reactivar
El sistema SHALL permitir desactivar un vehículo, tras confirmar, y reactivarlo sin confirmar. Al reactivarlo SHALL conservar la patente, el nombre y el límite que el servidor tenga en ese momento. Los vehículos no se pueden borrar.

#### Scenario: Desactivar
- **WHEN** se toca "Desactivar" en el detalle y se confirma
- **THEN** el vehículo muestra "Desactivado", sale del mapa y el botón pasa a decir "Reactivar"

#### Scenario: Falla la desactivación
- **WHEN** se confirma la desactivación y no hay conexión
- **THEN** se muestra el error y el vehículo sigue activo

#### Scenario: Otra persona lo cambió antes de reactivarlo
- **WHEN** otra persona baja a 50 km/h el límite de un vehículo desactivado y después se toca "Reactivar" en un teléfono que aún muestra 80 km/h
- **THEN** el vehículo queda activo con el límite de 50 km/h

### Requirement: Historial de posiciones
El detalle SHALL dibujar en un mapa el recorrido del vehículo con sus últimas 500 posiciones como máximo, y SHALL alargarlo con cada posición en vivo, sin repetir ni aceptar atrasadas. Al pasar de 500, SHALL quitar las más antiguas.

#### Scenario: Detalle abierto
- **WHEN** el historial cargó 500 posiciones y llegan 22 en vivo
- **THEN** el recorrido pasa por las 22, ya no incluye las 22 más antiguas y se lee "Historial: últimas 500 posiciones"

#### Scenario: Menos de 500
- **WHEN** el historial cargó 30 posiciones y llegan 2 en vivo
- **THEN** se lee "Historial: últimas 32 posiciones"

#### Scenario: Una sola posición
- **WHEN** el vehículo ha enviado 1 posición
- **THEN** se lee "Historial: última posición"

#### Scenario: Posición durante la carga
- **WHEN** llega una posición en vivo antes de que termine la primera carga
- **THEN** se agrega al terminar la carga, y no se repite si la respuesta ya la traía

#### Scenario: Sin historial
- **WHEN** el vehículo nunca ha enviado posiciones
- **THEN** se muestra "Este vehículo aún no tiene historial."

### Requirement: Seguir al vehículo en el detalle
Al tocar el marcador del vehículo en el mapa del detalle, el sistema SHALL acercar el mapa un nivel de zoom, sin pasar de 17, y centrar el vehículo deslizándose en 500 ms. SHALL seguirlo con cada posición nueva hasta que el mapa se mueva a mano. Sin haber tocado el marcador, MUST NOT mover el mapa.

#### Scenario: Tocar el marcador
- **WHEN** el mapa del detalle está en zoom 14 y se toca el marcador de SIM-003
- **THEN** en 500 ms SIM-003 queda en el centro del mapa, con zoom 15

#### Scenario: Posición nueva mientras lo sigue
- **WHEN** se está siguiendo a SIM-003 y llega otra posición suya
- **THEN** el mapa se desliza hasta dejarlo en el centro, sin cambiar el zoom

#### Scenario: Tocar de nuevo mientras lo sigue
- **WHEN** se está siguiendo a SIM-003 y se toca otra vez su marcador
- **THEN** el zoom no cambia

#### Scenario: Mover el mapa a mano
- **WHEN** se está siguiendo a SIM-003 y se arrastra el mapa
- **THEN** las posiciones siguientes ya no mueven el mapa

#### Scenario: Retomar tras mover el mapa
- **WHEN** se ha movido el mapa a mano, aunque siga deslizándose por inercia, y se toca otra vez el marcador
- **THEN** el mapa se acerca un nivel, centra a SIM-003 y vuelve a seguirlo

#### Scenario: Sin tocar el marcador
- **WHEN** el detalle está abierto, no se ha tocado el marcador y llega una posición nueva
- **THEN** el recorrido se alarga y el mapa se queda donde estaba

#### Scenario: Sin conexión en vivo
- **WHEN** se está siguiendo a SIM-003 y se corta la conexión en vivo
- **THEN** el mapa se queda en la última posición conocida y vuelve a seguirlo al reconectar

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
