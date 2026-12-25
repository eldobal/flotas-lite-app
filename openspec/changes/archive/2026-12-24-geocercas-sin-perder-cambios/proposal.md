# Proposal

## Why

Hoy se puede perder o repetir una geocerca sin que nadie lo note. Si se pierde la respuesta al guardar, reintentar crea otra igual y cada cruce genera dos alertas. Reactivar una geocerca puede borrar el borde que otra persona acaba de cambiar. Y salir del editor descarta el dibujo sin preguntar.

## What Changes

- Si no llega respuesta al crear una geocerca, el reintento revisa primero si el servidor ya la tiene. Si la tiene, la actualiza en vez de crear otra.
- Reactivar usa los datos que tiene el servidor en ese momento, no los que quedaron en el teléfono.
- Las geocercas se recargan al recuperar la conexión en vivo, igual que los vehículos y las alertas.
- Salir del editor con el dibujo cambiado pide confirmación.

## Capabilities

### New Capabilities
- Ninguna.

### Modified Capabilities
- `geocercas`: reintentar no duplica, reactivar no pisa cambios ajenos y salir del editor avisa.
- `tiempo-real`: las geocercas también se recargan al reconectar.

## Impact

- **Backend:** nada nuevo. Usa `GET`, `POST` y `PUT` de `/api/geofences`, que ya existen.
- **App:** repositorio, cubit, lista y editor de `geofences`, y el README, que hoy dice que las geocercas no se recargan.
- **Dependencias:** ninguna.

## Fuera de alcance

- Dos personas editando a la vez la misma geocerca: gana la última que guarda. Evitarlo exige que el backend guarde una versión de cada geocerca.
- Conservar el dibujo al cerrar la app.
- Borrar geocercas repetidas que ya existen: el servidor solo permite desactivarlas.
- La misma protección al crear vehículos: el servidor ya rechaza una patente repetida.
