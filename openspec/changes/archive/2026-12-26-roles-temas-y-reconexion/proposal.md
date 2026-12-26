# Proposal

## Why

El backend ya distingue administradores y conductores, pero la app no. Un conductor vería botones que responden 403 y, como la app siempre escucha la flota completa, el servidor le cerraría la conexión en vivo una y otra vez. Este cambio tiene que salir antes de crear conductores reales.

## What Changes

- La app conoce el rol y el vehículo de quien inició sesión, y los vuelve a consultar cada vez que conecta en vivo.
- Cada quien recibe en vivo solo lo que le corresponde: el administrador, toda la flota; el conductor, su vehículo; el conductor sin vehículo, nada.
- El conductor ve Mapa, Vehículos y Alertas, sin geocercas ni acciones de administración.
- Un conductor sin vehículo lee "Aún no tienes un vehículo asignado. Pídeselo a tu administrador."
- Si un administrador cambia el rol o el vehículo de alguien, su app descarta los datos anteriores y vuelve al mapa, sin cerrar sesión.
- Reconectar no renueva los tokens, salvo que estén por vencer o que el servidor los rechace.

Para el administrador, la app se ve y funciona igual que hoy.

## Capabilities

### New Capabilities
- `roles`: qué ve y qué puede hacer cada rol, y qué pasa cuando su acceso cambia.

### Modified Capabilities
- `sesion`: se guardan también el rol y el vehículo; cerrar sesión se ofrece en las secciones visibles.
- `tiempo-real`: lo que se recibe depende del rol, y el acceso se consulta en cada conexión.
- `mapa`: las geocercas son solo del administrador, y hay un mensaje para quien no tiene vehículo.
- `alertas`: reconocer y el contador son solo del administrador.

## Impact

- **Backend:** necesita `GET /api/auth/me`, que devuelve `role` y `vehicleId`. Está escrito y probado en `../flotas-lite`, pero **sin commit ni despliegue**. Tiene que estar en el servidor antes que esta versión de la app: sin él, la app muestra los datos pero no recibe nada en vivo. También usa lo que ya existe: `role` y `vehicleId` en el login y la renovación, y los temas `/topic/vehicles/{id}/positions` y `/topic/vehicles/{id}/alerts`.
- **App:** sesión, conexión en vivo, rutas y barra inferior en `core`; mapa, lista y detalle de vehículos, y alertas.
- **Dependencias:** ninguna.

## Fuera de alcance

- Cambiar la clave propia desde la app. Irá en otro cambio.
- Gestionar usuarios desde la app. Irá en otro cambio; mientras tanto se crean desde Swagger.
- Mostrar geocercas al conductor: el servidor no se las entrega.
- Adaptar a un solo vehículo textos que siguen siendo correctos, como "Ver toda la flota".
- Notificaciones push.
