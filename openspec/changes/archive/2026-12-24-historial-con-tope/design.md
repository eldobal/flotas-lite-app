# Design

## Context

Ver proposal.md, sección Why. `HistoryCubit` agrega posiciones en dos lugares: al llegar una en vivo y al mezclar las que esperaron una carga.

## Goals / Non-Goals

**Goals:**
- Un tope que valga en los dos lugares.

**Non-Goals:**
- Simplificar la línea del mapa.

## Decisions

**1. `HistoryCubit` corta a 500 en los dos lugares (presentation).** Usa el mismo número que pide el repositorio, como una sola constante del dominio. Se descartó recargar el historial al pasar el tope: serían peticiones de más para el mismo resultado.

## Risks / Trade-offs

- [Con el detalle abierto por horas, el comienzo del recorrido va desapareciendo] → Es lo mismo que se ve hoy al cerrar y volver a abrir el detalle.
