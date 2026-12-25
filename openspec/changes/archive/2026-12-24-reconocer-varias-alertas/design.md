# Design

## Context

Ver proposal.md, sección Why. `AlertsCubit` guarda juntas las pendientes (hasta 500) y las 100 más recientes, y les suma las que llegan en vivo. Por eso las pendientes en memoria pueden pasar de 500, el máximo que acepta el servidor.

La respuesta trae las alertas reconocidas sin un orden garantizado, y omite los ids que no existen. Reconocer dos veces no cambia nada: conserva la primera hora.

## Goals / Non-Goals

**Goals:**
- Lo que dice la confirmación es exactamente lo que se envía.
- Repetir después de un error es seguro.

**Non-Goals:**
- Agregar paginación a la lista de alertas.

## Decisions

**1. `AlertRepository.acknowledgeAll(List<int> ids)` devuelve `List<Alert>` (domain y data).** Una sola petición. Se descartó llamar varias veces al endpoint de una alerta: serían 500 peticiones.

**2. La página toma los ids antes de abrir la confirmación (presentation).** `AlertsCubit` ofrece `openIds`, con las 500 pendientes más recientes, y `acknowledgeAll(ids)`. Se descartó calcularlos al confirmar: podría incluir una alerta que nadie vio.

**3. Primero se aplica la respuesta, después se recarga.** `acknowledgeAll` reemplaza por id las alertas recibidas y luego llama a `load()`. `load()` no lanza errores: los deja en el estado, así que una recarga fallida no se confunde con un reconocimiento fallido.

**4. Un `SubmitCubit` propio para el botón.** Así bloquea el doble toque y muestra el error con `SubmitErrorListener`, igual que en cada alerta. El botón va bajo "Pendientes / Todas" y fuera de la lista, para que no se desplace con ella.

**5. El aviso usa la cantidad de alertas que devolvió el servidor.** Es lo que de verdad se reconoció.

## Risks / Trade-offs

- [La respuesta tarda más de 15 s o se pierde] → La app muestra el error aunque el servidor haya terminado. Al actualizar se ve el estado real, y repetir no hace daño.
- [Otra persona usa la app a la vez] → El servidor no transmite los reconocimientos: la otra persona los ve al actualizar, como hoy.
