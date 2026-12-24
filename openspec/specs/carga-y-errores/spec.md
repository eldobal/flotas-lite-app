# carga-y-errores Specification

## Purpose

Que todas las pantallas informen igual cuando cargan, están vacías o algo falla, sin perder lo que ya se veía ni lo que se escribió.

## Requirements

### Requirement: Estados de una lista
Las listas de vehículos, geocercas y alertas SHALL distinguir entre cargando, vacía, con error y con datos. Con datos SHALL poder actualizarse deslizando hacia abajo; vacías, con el botón "Actualizar"; y si falló la primera carga, con "Reintentar".

#### Scenario: Primera carga fallida
- **WHEN** la primera carga falla porque no hay conexión
- **THEN** se muestran "No se pudo conectar con el servidor. Revisa tu conexión." y "Reintentar"

#### Scenario: Falla al actualizar
- **WHEN** se ve la lista de vehículos y al actualizarla falla la conexión
- **THEN** los vehículos siguen en pantalla, con el error y "Reintentar" encima

### Requirement: Mensajes de error
El sistema SHALL mostrar el mensaje del servidor cuando rechaza una petición (4xx). Ante un fallo interno del servidor (5xx) MUST NOT mostrar su detalle técnico.

#### Scenario: Fallo interno
- **WHEN** el servidor responde 500 con un detalle técnico
- **THEN** se muestra "El servidor respondió con un error (500)." y no el detalle

#### Scenario: Respuesta que no es de la API
- **WHEN** una red wifi pública responde 200 con su propia página en vez de los datos
- **THEN** se muestra "No se pudo conectar con el servidor. Revisa tu conexión."

### Requirement: Errores en formularios
El sistema SHALL mostrar cada error de validación del servidor junto a su campo, conservar lo escrito mientras el formulario siga abierto y quitar el error al corregir. El error del dibujo de una geocerca no tiene campo y SHALL mostrarse sobre el botón "Guardar".

#### Scenario: Campo rechazado por el servidor
- **WHEN** el servidor rechaza la patente
- **THEN** el motivo se muestra en el campo "Patente", y desaparece al cambiar el texto

### Requirement: Envíos sin duplicar
El sistema SHALL deshabilitar el botón de un envío mientras espera la respuesta y SHALL ignorar los intentos repetidos.

#### Scenario: Doble toque
- **WHEN** se toca "Guardar" dos veces seguidas
- **THEN** el servidor recibe una sola petición

### Requirement: Conexión cifrada en producción
Una versión de producción MUST NOT arrancar si no se compiló con una dirección del servidor que empiece por "https://". En desarrollo SHALL usar por defecto el puerto 8080 del equipo.

#### Scenario: Producción sin dirección
- **WHEN** se abre una versión de producción compilada sin la dirección del servidor
- **THEN** la app no arranca

### Requirement: Idioma y tema
El sistema SHALL mostrar sus textos en español, pedir al servidor los suyos en español y seguir el tema claro u oscuro del teléfono.

#### Scenario: Teléfono en inglés
- **WHEN** el teléfono está en inglés
- **THEN** la app se muestra en español
