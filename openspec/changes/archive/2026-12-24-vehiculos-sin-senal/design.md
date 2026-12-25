# Design

## Context

Ver proposal.md, sección Why. Hoy cada posición lleva `recordedAt` (la hora del GPS o, si no la envía, la del servidor), y la app la conserva en `VehiclePosition`. `Vehicle` es el objeto de dominio; `FleetCubit` mantiene la lista y se actualiza con `/topic/fleet`. Las tarjetas están en `vehicles_page.dart`; el marcador, en `vehicle_marker.dart`; el resumen, en `map_page.dart` (`VehicleSummary`), que también usa el detalle. `LiveClient.offline` ya expone si la conexión en vivo está caída. Hoy nada cambia con el tiempo: la app solo se actualiza cuando llega una posición.

## Goals / Non-Goals

**Goals:**
- Que el estado sin señal se vea en la lista, el mapa, el resumen y el detalle, con el mismo umbral.
- Que la regla viva en el dominio y se pruebe con un reloj falso.
- Que el aviso aparezca cuando se cumple el umbral, sin una posición nueva.

**Non-Goals:**
- No se cambia el backend ni el protocolo en vivo.
- No se avisa con notificaciones ni alertas del servidor.
- No se configura el umbral.

## Decisions

**1. La regla está en `Vehicle`, con el reloj recibido por parámetro.** `Vehicle.silenceAt(DateTime now)` devuelve cuánto lleva sin señal, solo si el vehículo está activo, tiene posición y `now - recordedAt` supera 5 minutos; si no, null. El umbral es una constante de la misma clase, sin configuración. Se descartó calcularlo en la presentación: así la regla se prueba sin widgets y no se duplica entre lista, marcador y resumen.

**2. El reloj de la flota es un `ValueListenable<SignalClock>` (hora y conexión) que avanza cada 30 s.** `FleetCubit` lo actualiza con un `Timer` periódico y lo cancela en `close()`. La función que da la hora se puede reemplazar, para los tests y los previews. El reloj también avanza al terminar cada carga, porque en segundo plano el `Timer` no corre. Las pantallas escuchan con `ValueListenableBuilder` y recalculan el aviso sin emitir un estado nuevo. Se descartó emitir un estado en cada tick: `ListState` se compara por valor, así que habría que tocar `core/`, y cada tick reconstruiría la lista entera. Se descartó avisar solo cuando cambia el conjunto de vehículos sin señal: el texto "hace" con el tiempo se quedaría congelado entre cambios. Con 30 s, el minuto mostrado puede retrasarse hasta medio minuto.

**3. Sin conexión en vivo, el texto cambia a "Sin datos".** `FleetCubit` recibe `LiveClient.offline` y lo incluye en su reloj. Si está caído, el aviso dice "Sin datos desde hace" con el tiempo, porque la app no puede distinguir un GPS mudo de una conexión caída. El umbral es el mismo. Se descartó seguir diciendo "Sin señal": mostraría un corte de la app como un fallo del vehículo.

**4. El color gris vive en `MapColors`.** El mapa no usa el tema (regla del proyecto), así que `app_map.dart` define `MapColors.noSignal`. El marcador lo usa en lugar de `MapColors.danger` aunque supere el límite.

**5. El tiempo usa la unidad más grande que cabe, sin redondear hacia arriba.** Hasta 59 min, minutos: 59 min 59 s muestra "59 min". Desde 1 h, horas: 1 h muestra "1 h", 23 h 59 min muestra "23 h". Desde 24 h, días: "1 día", "2 días". Así el número nunca pasa de 2 dígitos. Se descartó seguir en minutos: 4320 min no se lee de un vistazo.

## Risks / Trade-offs

- **Relojes distintos.** La antigüedad compara la hora del GPS con la del teléfono. Si el teléfono tiene más de 5 minutos de desfase, todos los vehículos aparecen sin señal, o ninguno. La app no lo detecta. Mitigación posible en el futuro: usar la hora del servidor, que hoy no se expone. Queda fuera de este cambio y debe verificarse en el dispositivo.
- **Un GPS con el reloj atrasado** puede aparecer sin señal aunque sí envíe. El backend rechaza lecturas adelantadas más de 5 minutos, pero acepta las atrasadas, así que no lo corrige.
- **Reconstrucciones cada 30 s.** Con pocos vehículos es despreciable; con cientos, convendría que cada tarjeta escuche solo su propio estado.
- **Minuto que se atrasa hasta 30 s**, por la decisión 2.
