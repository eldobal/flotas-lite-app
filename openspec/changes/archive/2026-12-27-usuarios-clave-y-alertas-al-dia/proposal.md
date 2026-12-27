# Proposal

## Why

Para crear un conductor hay que usar Swagger, que además se cierra al publicar el backend, y nadie puede cambiar su propia clave desde la app. Por otro lado, el servidor ya informa cuándo pasó cada alerta y cuándo la reconoce otra persona, pero la app todavía no lo aprovecha.

## What Changes

- El administrador ve, crea, edita, desactiva y reactiva usuarios, les asigna un vehículo y les restablece la clave.
- Cada persona puede cambiar su propia clave. Al hacerlo se cierran todas sus sesiones y vuelve a entrar con la nueva.
- El botón "Cerrar sesión" pasa a un menú "Cuenta", junto a "Cambiar clave" y, para el administrador, "Usuarios".
- Cada alerta muestra la hora en que pasó. Si llegó 5 minutos o más tarde, también dice cuándo llegó.
- Una alerta que reconoce otra persona sale de "Pendientes" sin recargar.

## Capabilities

### New Capabilities
- `usuarios`: ver y gestionar las cuentas de administradores y conductores.

### Modified Capabilities
- `alertas`: la hora que se muestra es la del hecho, y los reconocimientos de otras personas llegan en vivo.
- `sesion`: cambiar la clave propia, y cerrar sesión desde el menú "Cuenta".
- `roles`: las pantallas de usuarios son solo del administrador.

## Impact

- **Backend:** usa endpoints que ya están publicados: `GET/POST /api/users`, `PUT /api/users/{id}`, `PUT /api/users/{id}/password` y `PUT /api/auth/password`. Lo nuevo está escrito y probado en `../flotas-lite`, pero **sin commit ni despliegue**: el campo `occurredAt` en las alertas y el envío de los reconocimientos por `/topic/alerts` y `/topic/vehicles/{id}/alerts`. Con un servidor anterior, la app muestra la hora de llegada y los reconocimientos ajenos aparecen al recargar, como hoy.
- **App:** feature nueva `users`; cambios en `alerts`, `auth` y las rutas.
- **Dependencias:** ninguna.

## Fuera de alcance

- Borrar usuarios o cambiar su correo: el servidor no lo permite.
- Recuperar una clave olvidada por correo. La restablece un administrador.
- Ver en vivo los cambios que otra persona hace en vehículos, geocercas o usuarios.
- Mostrar el nombre de quien inició sesión: el servidor no lo informa en `/api/auth/me`.
