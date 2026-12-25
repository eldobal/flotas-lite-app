# Proposal

## Why

Las alertas solo se pueden reconocer de a una. Con cientos o miles pendientes, la lista deja de servir para ver lo que necesita atención y el contador se queda en "99+".

## What Changes

- "Pendientes" suma el botón "Reconocer todas", visible cuando hay 2 o más.
- Pide confirmación con la cantidad exacta y reconoce solo las que ya están en la lista, hasta 500 por vez.
- Al terminar, avisa cuántas reconoció y carga las siguientes, si las hay.
- Nunca reconoce una alerta que llegó después de abrir la confirmación.

## Capabilities

### New Capabilities
- Ninguna.

### Modified Capabilities
- `alertas`: se pueden reconocer varias alertas a la vez.

## Impact

- **Backend:** necesita `POST /api/alerts/acknowledge` con `{"ids": [...]}`, de 1 a 500 ids. Ya existe desde `3a2ae2e`; un servidor anterior no lo tiene.
- **App:** repositorio, cubit y página de `alerts`.
- **Dependencias:** ninguna.

## Fuera de alcance

- Vaciar todas las pendientes del servidor de una vez: marcaría alertas que nadie vio. Con 8.000 pendientes hacen falta 16 pasadas.
- Elegir varias alertas con selección múltiple.
- Deshacer: el servidor no permite volver una alerta a pendiente.
- Mostrar el total de pendientes del servidor: la API no lo informa.
