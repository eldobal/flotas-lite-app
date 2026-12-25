# Proposal

## Why

El backend ya avisa con una alerta cuando un vehículo deja de enviar posiciones (`NO_SIGNAL`), pero la app la muestra con el mismo ícono que un tipo desconocido. Además, el backend ahora rechaza límites de velocidad mayores que 400 km/h, y la app solo dice "Revisa los datos marcados." sin marcar ninguno.

## What Changes

- Las alertas de vehículo sin señal tienen un ícono propio, en el gris que ya usa el mapa para ese estado.
- Al crear o editar un vehículo, un límite mayor que 400 km/h se avisa en su campo con "Máximo 400 km/h" y no se envía.

## Capabilities

### New Capabilities
- Ninguna.

### Modified Capabilities
- `alertas`: las alertas de vehículo sin señal se distinguen de las demás.
- `vehiculos`: el límite de velocidad tiene un máximo de 400 km/h.

## Impact

- **Backend:** nada nuevo. `GET /api/alerts` y `/topic/alerts` ya envían `NO_SIGNAL` (`ee15088`), y el máximo de 400 km/h existe desde `5e450c3`.
- **App:** tipo de alerta y su traducción en `alerts`, validador del límite en `core/validators.dart` y formulario de vehículos.
- **Dependencias:** ninguna.

## Fuera de alcance

- Cambiar el texto de la alerta: lo escribe el servidor al crearla ("SIM-001 sin señal hace 5 min") y no avanza con el tiempo.
- Reactivar un vehículo guardado antes con un límite mayor que 400: el servidor lo rechaza y hay que editar primero el límite.
- El texto "Este vehículo aún no tiene historial." cuando las posiciones se borraron por tener más de 30 días.
