# roles Specification

## Purpose

Que cada persona vea y pueda hacer en la app solo lo que le corresponde a su rol, y que un cambio de acceso se note sin volver a iniciar sesión. El permiso lo decide siempre el servidor.

## Requirements

### Requirement: Rol de quien usa la app
El sistema SHALL adaptar sus pantallas al rol y al vehículo que informa el servidor: administrador (`ADMIN`) o conductor (`DRIVER`). Un rol que la app no conoce SHALL tratarse como conductor, el de menos permisos.

#### Scenario: Entra un administrador
- **WHEN** inicia sesión un usuario con rol `ADMIN`
- **THEN** ve Mapa, Vehículos, Geocercas y Alertas, con todas sus acciones

#### Scenario: Rol desconocido
- **WHEN** el servidor informa el rol `SUPERVISOR`
- **THEN** la app muestra solo las secciones y acciones de un conductor

### Requirement: Secciones del conductor
El sistema SHALL mostrar al conductor solo Mapa, Vehículos y Alertas, y MUST NOT pedir las geocercas al servidor.

#### Scenario: Barra inferior
- **WHEN** entra un conductor
- **THEN** la barra muestra "Mapa", "Vehículos" y "Alertas", y al tocar "Alertas" se abren las alertas

#### Scenario: Geocercas
- **WHEN** un conductor abre el mapa, y también cuando la conexión en vivo se recupera
- **THEN** el servidor no recibe ninguna petición a `/api/geofences`

### Requirement: Acciones solo del administrador
Crear, editar, desactivar y reactivar vehículos o geocercas, generar claves del GPS y reconocer alertas SHALL ofrecerse solo al administrador. Esto limita los requisitos de `vehiculos`, `geocercas` y `alertas` que describen esas acciones.

#### Scenario: Lista de vehículos del conductor
- **WHEN** un conductor abre "Vehículos"
- **THEN** ve solo su vehículo y no se ofrece "Nuevo vehículo"

#### Scenario: Detalle del conductor
- **WHEN** un conductor abre el detalle de su vehículo
- **THEN** ve su historial y puede abrir sus viajes, y no se ofrecen "Editar", "Desactivar" ni "Reactivar"

#### Scenario: El servidor rechaza una acción
- **WHEN** a un administrador le quitan el rol, su app aún no lo sabe y toca "Guardar" en un vehículo
- **THEN** se muestra "No tienes permiso para esto" y la app no renueva los tokens

### Requirement: Pantallas de administración protegidas
El sistema SHALL llevar al mapa a un conductor que intente abrir la lista o el editor de geocercas, el formulario de un vehículo, o la lista o el formulario de usuarios.

#### Scenario: Ruta directa
- **WHEN** un conductor abre `/vehicles/new`, `/vehicles/1/edit`, `/geofences`, `/geofences/new`, `/geofences/1/edit`, `/users`, `/users/new` o `/users/1/edit`
- **THEN** ve el mapa

### Requirement: Conductor sin vehículo
Mientras un conductor no tenga un vehículo asignado, el sistema SHALL mostrar en Mapa y en Vehículos "Aún no tienes un vehículo asignado. Pídeselo a tu administrador."

#### Scenario: Sin vehículo
- **WHEN** entra un conductor sin vehículo
- **THEN** lee ese mensaje en Mapa y en Vehículos, y no ve "Sin conexión en vivo. Reintentando…"

#### Scenario: Sin vehículo y sin red
- **WHEN** entra un conductor sin vehículo y la carga de la lista falla porque no hay conexión
- **THEN** en Vehículos se muestran "No se pudo conectar con el servidor. Revisa tu conexión." y "Reintentar"

#### Scenario: Le asignan su primer vehículo
- **WHEN** ese conductor tiene la app abierta y un administrador le asigna SIM-001
- **THEN** en un máximo de 15 segundos, con red, ve SIM-001 y recibe sus posiciones en vivo, sin tocar nada

### Requirement: Cambio de acceso con la sesión abierta
Cuando cambian el rol o el vehículo, el sistema SHALL descartar los vehículos, las geocercas y las alertas que tenía en memoria, pedirlos de nuevo y volver al mapa, cerrando lo que estuviera abierto encima. MUST NOT cerrar la sesión. Si no cambiaron, MUST NOT mover a nadie de su pantalla.

#### Scenario: Cambio de vehículo
- **WHEN** un conductor mira el detalle de SIM-001 y un administrador le asigna SIM-002
- **THEN** la app vuelve al mapa, muestra SIM-002 y no muestra SIM-001, tampoco si falla la carga nueva

#### Scenario: Cambio en segundo plano
- **WHEN** a un conductor le cambian el vehículo de SIM-001 a SIM-002 con la app oculta y después vuelve a ella
- **THEN** ve SIM-002 y recibe solo sus posiciones

#### Scenario: Deja de ser administrador
- **WHEN** un administrador dibuja una geocerca y otro lo pasa a conductor
- **THEN** la app vuelve al mapa sin preguntar por el dibujo, y desaparece "Geocercas"

#### Scenario: Pasa a ser administrador
- **WHEN** un conductor pasa a administrador con la app abierta
- **THEN** aparece "Geocercas" y ve toda la flota en vivo

#### Scenario: Resumen abierto en el mapa
- **WHEN** un conductor tiene abierto el resumen de SIM-001 y le asignan SIM-002
- **THEN** el resumen de SIM-001 se cierra

#### Scenario: Reconexión sin cambios
- **WHEN** la conexión en vivo se corta y se recupera mientras se edita un vehículo, y el acceso es el mismo
- **THEN** el formulario sigue abierto con lo escrito
