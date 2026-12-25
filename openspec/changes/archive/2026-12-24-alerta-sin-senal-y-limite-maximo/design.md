# Design

## Context

Ver proposal.md, sección Why. `AlertModel` traduce los tipos que conoce y deja el resto en `AlertType.unknown`. El formulario valida el límite con una función escrita ahí mismo, mientras que patente y nombre usan `core/validators.dart`.

El servidor informa el exceso de 400 con el campo `limiteRazonable` y no `speedLimitKmh`, porque lo valida un método y no una anotación del campo. Por eso el formulario no lo puede marcar.

## Goals / Non-Goals

**Goals:**
- Un tipo desconocido sigue sin romper la lista.
- Un solo validador del límite para crear y editar.

**Non-Goals:**
- Traducir los nombres internos de validación del backend.

## Decisions

**1. Tipo nuevo `AlertType.noSignal` (domain) traducido en `AlertModel` (data).** La página (presentation) elige el ícono con un `switch` sin caso por defecto: si falta un tipo, no compila. Se descartó decidir por el texto del mensaje, que puede cambiar.

**2. Ícono `Icons.sensors_off` en gris.** El gris ya significa "sin señal" en el mapa, y el rojo queda solo para velocidad y errores. El tipo desconocido también es gris, así que los distingue el ícono. Los colores salen del tema porque la alerta no va sobre el mapa.

**3. `validateSpeedLimit` en `core/validators.dart`.** Devuelve "Escribe un número mayor que 0" o "Máximo 400 km/h". Se descartó traducir `limiteRazonable` a `speedLimitKmh`: es un nombre interno de Java, y con la validación previa ese error ya no llega desde el formulario.

## Risks / Trade-offs

- [El servidor cambia el máximo] → La app seguiría pidiendo 400. El valor queda en un solo lugar.
