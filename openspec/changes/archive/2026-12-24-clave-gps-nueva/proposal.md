# Proposal

## Why

La clave del GPS se muestra una sola vez, al crear el vehículo. Si se pierde, se filtra o se cambia el dispositivo, hoy la única salida desde la app es crear otro vehículo y perder la continuidad del historial.

## What Changes

- "Editar vehículo" suma el botón "Generar clave nueva".
- Pide confirmación, porque la clave anterior deja de funcionar al instante.
- Muestra la clave nueva en el mismo diálogo que al crear un vehículo, y al cerrarlo se sigue en el formulario.
- Si se corta la conexión, avisa que la clave anterior puede haber dejado de funcionar.

## Capabilities

### New Capabilities
- Ninguna.

### Modified Capabilities
- `vehiculos`: la clave del GPS se puede volver a generar.

## Impact

- **Backend:** necesita `POST /api/vehicles/{id}/device-key`, sin cuerpo, que responde el vehículo y la clave. Ya existe desde `3a2ae2e`; un servidor anterior no lo tiene.
- **App:** repositorio, `FleetCubit` y formulario de `vehicles`.
- **Dependencias:** ninguna.

## Fuera de alcance

- Ver la clave actual: el servidor guarda solo su hash.
- Mantener las dos claves activas por un tiempo.
- Saber si el GPS ya usa la clave nueva: se nota cuando vuelven a llegar posiciones.
