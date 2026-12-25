# Design

## Context

Ver proposal.md, sección Why. `AlertsCubit` junta en una sola lista las pendientes cargadas, las 100 más recientes y las que llegan en vivo. Por eso la cantidad en memoria no dice si el servidor cortó la lista: puede haber 503 sin que falte ninguna, o 499 después de reconocer una y faltar miles.

## Goals / Non-Goals

**Goals:**
- Decidir solo con lo que respondió el servidor.

**Non-Goals:**
- Pedir más de 500.

## Decisions

**1. `AlertsCubit` guarda si la última carga de pendientes vino completa (presentation).** Lo fija en `merge`, contando las pendientes de la respuesta antes de mezclarlas con las que llegaron en vivo, y no cambia al reconocer ni con las alertas en vivo. Se descartó contar los elementos en pantalla, por lo explicado en Context.

**2. El 500 pasa a ser una constante del dominio.** Hoy está escrito en el repositorio y en el cubit; con este cambio serían tres lugares.

**3. El aviso va bajo "Pendientes / Todas", fuera de la lista (presentation).** Junto a "Reconocer todas", para que no se desplace.

## Risks / Trade-offs

- [Hay exactamente 500 pendientes] → El aviso aparece sin que falte ninguna. Por eso dice "Puede haber más".
