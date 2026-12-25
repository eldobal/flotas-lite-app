# Design

## Context

Ver proposal.md, sección Why. El endpoint responde `distanceKm`, `trips` (inicio, fin, distancia y velocidad máxima) y `stops` (inicio, fin y coordenadas), en dos listas separadas. Calcula al pedirlo y acepta hasta 7 días.

- El rango incluye ambos extremos, y las fechas deben llevar zona: sin la `Z` responde 400.
- `distanceKm` es la suma de los viajes.
- Un silencio largo también corta un viaje, así que puede haber dos viajes seguidos sin parada entre ellos.
- `ListCubit` conserva los elementos anteriores mientras carga y si falla. Es lo correcto al actualizar, pero no al cambiar de día.

## Goals / Non-Goals

**Goals:**
- Reusar `ListCubit` y `AsyncList`, con sus estados de carga, vacío y error.
- No repetir en la app los umbrales del servidor (velocidad de detenido, minutos de parada, silencio).

**Non-Goals:**
- Guardar en memoria los días ya vistos.

## Decisions

**1. Dentro de `vehicles`, no como feature nueva.** El endpoint cuelga de un vehículo y la pantalla se abre desde su detalle. `domain/trip.dart` define `sealed class TripEvent` con `Trip` y `Stop`; `data/trip_model.dart` traduce el JSON y une las dos listas ordenadas por inicio.

**2. `VehicleRepository.trips(int id, {required DateTime from, required DateTime to})` devuelve `List<TripEvent>`.** El total se suma desde los viajes, así que no hace falta otra entidad para el resumen.

**3. Un `TripsCubit` por día (presentation).** Extiende `ListCubit<TripEvent>`. La página guarda el día elegido y crea el cubit con una clave por día: al cambiarlo, el anterior se cierra y su respuesta se descarta. Se descartó un cubit con el día en el estado: habría que limpiar la lista a mano y distinguir respuestas viejas.

**4. El día se calcula con el calendario.** De `DateTime(año, mes, día)` hasta un microsegundo antes de `DateTime(año, mes, día + 1)`, ambos en UTC al enviarlos. Se descartó sumar 24 horas: falla en los cambios de hora. Qué día es hoy sale de `FleetCubit.clock`, que en los tests se puede fijar.

**5. Ruta `/vehicles/:id/trips` y botón junto a "Desactivar" en el detalle.** Los dos botones van en un `Wrap`, para que con letra grande pasen a dos líneas. Se descartaron las pestañas dentro del detalle: la lista quedaría en media pantalla.

**6. `formatKm` y `formatDuration` en `core/format.dart`.** Kilómetros con un decimal y coma; duración en horas y minutos. El formato de "sin señal" no sirve aquí, porque descarta los minutos después de una hora.

## Risks / Trade-offs

- [Un día completo del simulador son unas 39.000 posiciones y el servidor las lee todas en cada consulta] → La respuesta es pequeña y, medida en local con 39.000 posiciones, tarda entre 0,1 y 0,2 s. El límite de espera de la app es de 15 s.
- [El plazo de 30 días se configura en el servidor] → Si cambia, los días borrados se verían vacíos. La app usa un solo valor.
- [El simulador nunca se detiene] → Sus días muestran un solo viaje largo, sin paradas. Para probar paradas hace falta un vehículo con lecturas preparadas.
