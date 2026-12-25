# Proposal

## Why

La app pide como máximo 500 alertas pendientes, pero no dice que puede haber más. Con 5.994 pendientes en la base local se ven 500, y alguien puede creer que ya revisó todo.

## What Changes

- "Pendientes" muestra un aviso cuando el servidor entregó 500: "Se muestran las 500 pendientes más recientes. Puede haber más."
- El aviso sigue visible al reconocer algunas y desaparece cuando una recarga trae menos de 500.

## Capabilities

### New Capabilities
- Ninguna.

### Modified Capabilities
- `alertas`: la lista avisa cuando puede estar incompleta.

## Impact

- **Backend:** nada nuevo. Usa `GET /api/alerts?open=true&limit=500`, que ya existe.
- **App:** cubit y página de `alerts`.
- **Dependencias:** ninguna.

## Fuera de alcance

- Mostrar el total de pendientes o cargar más páginas: la API no informa el total ni pagina.
- Cambiar el contador de la barra: ya muestra "99+".
