# Design

## Context

Ver proposal.md, sección Why. `_MapHeader` en `map_page.dart` muestra el título "Mapa" en una tarjeta, junto al botón de cerrar sesión. `_visible` ya filtra los vehículos que se ven en el mapa: activos con posición. El criterio de "sin señal" y el texto "sin datos" se definieron en el cambio `vehiculos-sin-senal` (`Vehicle.silenceAt`, `formatSilence`) y el reloj de la flota (`FleetCubit.clock`, que avanza cada 30 s y al recargar).

## Goals / Non-Goals

**Goals:**
- Que el conteo use las mismas reglas que el mapa y los avisos, sin duplicarlas.
- Que el encabezado se mantenga en una línea, incluso con letra grande.

**Non-Goals:**
- No se cuenta a los vehículos sin posición ni a los desactivados.
- No se cambia el botón de cerrar sesión ni la barra inferior.

## Decisions

**1. El conteo vive en el dominio, en `FleetSummary`.** Es una clase pura con `FleetSummary.of(items, now)` que devuelve cuántos vehículos se ven y cuántos están sin señal. Usa `Vehicle.isOnMap` (la misma regla que el mapa) y `silenceAt`, así que no duplica ninguna. Se descartó contar dentro del widget: no se podría probar sin pantalla.

**2. El texto del encabezado usa el reloj de la flota.** Un `ValueListenableBuilder` sobre `FleetCubit.clock` recalcula el conteo cada vez que avanza el reloj, igual que los marcadores. Así el resumen cambia al cumplirse los 5 minutos, sin emitir un estado nuevo. Se descartó contar en el estado del cubit: obligaría a tocar `core/` otra vez.

**3. Sin conexión, "sin datos".** Se usa `clock.offline`, con el mismo criterio que el aviso de cada vehículo. Así el encabezado no afirma un fallo del GPS si lo que cayó fue la conexión.

**4. Texto con elipsis.** El texto ocupa una sola línea y se recorta con puntos suspensivos si no cabe, junto al botón de cerrar sesión. Se prueba con letra al 150 %.

## Risks / Trade-offs

- **Vehículos sin posición fuera del conteo.** Un vehículo activo que nunca ha enviado nada no aparece en "N vehículos". Es lo que se ve en el mapa, pero la persona puede preguntarse dónde está. Se deja explícito en la spec.
- **Texto largo en pantallas chicas.** Con letra grande y muchos vehículos, el texto se recorta. La cifra importante queda al principio.
- **Minuto de retraso de hasta 30 s**, como en los avisos de cada vehículo.
