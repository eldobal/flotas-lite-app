# Design

## Context

Ver proposal.md, sección Why. Requiere aplicado el cambio `viajes-y-paradas`: usa su lista, `Trip` y los formatos.

- El servidor entrega las posiciones de la más nueva a la más antigua, 500 por petición como máximo. La siguiente página se pide con la hora (`before`) y el `id` (`beforeId`) de la última recibida, siempre juntos.
- `VehiclePosition` no tiene `id`, y las posiciones en vivo tampoco lo traen.
- El simulador envía unas 30 posiciones por minuto: 5.000 cubren cerca de 2 h 45 min. Con un GPS que envía cada 10 segundos cubren casi 14 horas.
- `AppMap` encuadra sus puntos solo al abrirse.

## Goals / Non-Goals

**Goals:**
- Que la paginación no salga de `data`.
- Un número máximo de peticiones conocido de antemano.

**Non-Goals:**
- Paginar el historial del detalle.

## Decisions

**1. `VehicleRepository.route(int id, {required DateTime from, required DateTime to})` devuelve `List<VehiclePosition>`.** El repositorio pide las páginas una tras otra y termina cuando una trae menos de 500 o al llegar a 10. El `id` y la hora del cursor se leen del JSON y se reenvían tal como llegaron, para no perder precisión. Se descartó agregar `id` a `VehiclePosition`: solo lo necesita la paginación.

**2. Es parcial si la posición más antigua es posterior al inicio del viaje.** El servidor empieza cada viaje justo en una posición. Así un viaje de exactamente 5.000 no muestra un aviso falso, y sí lo muestra uno cuyo comienzo ya se borró por antigüedad. No hace falta que el repositorio lo informe.

**3. `RouteCubit` extiende `ListCubit<VehiclePosition>` y expone `partialSince` (presentation).** Reusa carga, error y reintento. No escucha las posiciones en vivo: el viaje ya terminó o se vio hasta cierta hora.

**4. El mapa se crea cuando termina la carga.** Es lo que permite encuadrar el recorrido completo. Hasta entonces hay un indicador de espera.

**5. Ruta `/vehicles/:id/trips/route`, con el viaje como `extra`.** La página necesita el horario, la distancia y la velocidad que la lista ya tiene. Si se llega sin él, se vuelve a la lista de viajes. Se descartó ponerlo todo en la dirección: la app no abre enlaces externos.

**6. Línea y marcas con `MapColors`.** El mapa es claro también en modo oscuro.

## Risks / Trade-offs

- [Los viajes del simulador duran el día entero y casi siempre se verán parciales] → El aviso dice desde qué hora. No representa a un GPS real.
- [10 peticiones seguidas con mala conexión] → Pueden tardar, y si una falla se reintenta desde el principio. En local, con un script que pagina igual que la app, 1.261 posiciones tomaron 3 peticiones y 0,24 s, y 5.000 tomaron 10 peticiones y 0,40 s. Es más simple que guardar el avance.
- [Llegan lecturas atrasadas mientras se pagina] → El cursor evita repetidas; una atrasada anterior al cursor se incluye y una posterior no aparece hasta reabrir el viaje.
- [go_router pierde el `extra` si se refrescan las rutas] → Hoy solo se refrescan al entrar o salir de la sesión, y ahí se va a otra pantalla. Si algún día la sesión avisa en otros momentos, el recorrido abierto volvería a la lista de viajes: habría que pasar el viaje en la dirección.
