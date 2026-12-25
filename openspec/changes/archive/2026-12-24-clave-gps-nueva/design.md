# Design

## Context

Ver proposal.md, sección Why. El formulario de vehículos ya muestra la clave en `_DeviceKeyDialog` y no deja salir mientras su `SubmitCubit` está enviando. La respuesta del endpoint tiene la misma forma que la de crear: vehículo y clave.

## Goals / Non-Goals

**Goals:**
- Que la clave nueva no se pierda por salir de la pantalla ni por guardar a la vez.
- No guardar la clave en el estado de ningún cubit.

**Non-Goals:**
- Recuperar una clave cuya respuesta se perdió: se genera otra.

## Decisions

**1. `VehicleRepository.regenerateKey(int id)` devuelve el mismo par de vehículo y clave que `create` (domain y data).** El tipo pasa a llamarse `VehicleWithKey`, porque ya no es solo de vehículos nuevos. `FleetCubit.regenerateKey(id)` devuelve solo la clave, como ya hace `create`.

**2. El mismo `SubmitCubit` del formulario (presentation).** Bloquea la salida y evita guardar y generar a la vez. Se descartó uno propio: habría que coordinar dos envíos para el botón atrás. A cambio, "Guardar" muestra el indicador de espera mientras se genera la clave.

**3. El texto del corte se decide en el formulario.** `ApiException.status` es null cuando no hubo respuesta; en ese caso se lanza otra `ApiException` con el texto de la spec. El mensaje común, "Revisa tu conexión", haría pensar que nada cambió.

**4. El botón va debajo de "Guardar", con menos peso visual.** Se descartó ponerlo en el detalle: es una acción poco frecuente y con consecuencias.

## Risks / Trade-offs

- [El GPS queda sin enviar hasta configurarle la clave nueva] → Lo dice la confirmación. Pasados unos 5 minutos el servidor crea la alerta de sin señal.
- [Vehículos del perfil demo] → Generar una clave para SIM-001 detiene su simulación hasta reiniciar el backend. Es propio del simulador y no se avisa en la app.
