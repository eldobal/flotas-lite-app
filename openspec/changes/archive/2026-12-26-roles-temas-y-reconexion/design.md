# Design

## Context

Ver proposal.md, sección Why. Lo que condiciona el diseño:

- **El servidor cierra la conexión en vivo** al cambiar el rol, el vehículo, la clave o el estado de una cuenta. Cambiar el rol o el vehículo no invalida los tokens. Suscribirse a un tema ajeno devuelve un ERROR y también cierra.
- **Un refresh token usado dos veces con más de 30 s de diferencia cierra la sesión.** Con mala señal la respuesta puede perderse, así que cada renovación innecesaria es un riesgo.
- **`stomp_dart_client` no informa el motivo del cierre.** Solo aparece como texto en los mensajes de depuración.
- **`SessionManager` solo avisa al entrar o salir**, y `ListCubit.load()` conserva los datos anteriores si la carga falla.
- **Las pantallas de administración se abren con `push`.** En go_router 18.2.1, un aviso de `refreshListenable` reevalúa solo la ruta base y conserva lo apilado.

## Goals / Non-Goals

**Goals:**
- Ningún cambio de acceso pasa inadvertido mientras hay conexión.
- Un solo lugar decide el rol: la sesión.

**Non-Goals:**
- Permisos configurables o más de dos roles.
- Reemplazar los controles del servidor: ocultar un botón es comodidad, no seguridad.

## Decisions

**1. `Access` (rol y vehículo) vive en `core/session`, junto a los tokens.** Compara por valor y se guarda en el mismo registro. Si falta el rol, se trata como `ADMIN`: la migración V8 dejó así a todas las cuentas que ya existían, y el servidor sigue decidiendo. Si el rol es desconocido, `DRIVER`.

**2. `SessionManager.syncAccess()` consulta `GET /api/auth/me`.** Usa el Dio sin interceptor, con el access token en la cabecera. Ante un 401 llama a `refresh()`, cuya respuesta ya trae el acceso. Al aplicar el resultado parte de los tokens **actuales**, no de los que había antes de esperar: si no, podría volver a guardar un refresh token ya usado. Si mientras tanto se cerró la sesión o se inició otra, lo descarta. `SessionManager` avisa cuando cambia el acceso, venga de `/me` o de una renovación; renovar sin cambios no avisa.

**3. Se pregunta después de conectar y antes de suscribirse.** El orden en `LiveClient` es: conectar, `syncAccess()`, suscribir, quitar el aviso de sin conexión y avisar que hay que recargar. Una vez conectado, cualquier cambio posterior hace que el servidor cierre, así que no queda un hueco. Alternativas descartadas:
- Preguntar antes de conectar: un cambio entre ambos pasos no se notaría si el conductor no tenía vehículo o si pasó a administrador.
- Renovar los tokens en cada reconexión: arriesga la sesión con mala señal.
- Leer el motivo del cierre: depende de un texto de depuración del paquete.

**4. Si `/me` falla, no se suscribe con lo guardado.** Reintenta cada 5 s mientras esa conexión siga viva, con el aviso visible. Con un acceso viejo, el error podría ser silencioso: un conductor recién asignado no recibiría nada y no vería ningún aviso.

**5. Cada conexión lleva un número.** `stale()` compara el cliente, que es el mismo en todas las reconexiones automáticas. El número aumenta al conectar y al cortarse, y se revisa después de cada espera: así una respuesta tardía no se suscribe en una conexión cerrada ni duplica suscripciones.

**6. Solo un ERROR recibido antes de quedar conectado marca el token como rechazado.** Un ERROR al suscribirse es un problema de permiso, y renovar no lo arregla.

**7. Los datos se recrean dentro de `SessionScope`, no `SessionScope` entero.** Los cubits llevan una clave con el acceso; al cambiar, se crean de nuevo, vacíos y cargando. `LiveClient` queda por fuera. Se descartó poner la clave en `SessionScope`: el nuevo llamaría a `start()` antes de que el viejo llamara a `stop()`, y la conexión quedaría apagada.

**8. Al cambiar el acceso, `SessionScope` navega con `go('/map')`.** Quita también lo apilado con `push`. El `redirect` protege además las rutas directas. El resumen del mapa vive en una hoja que `go` no cierra si ya se estaba en el mapa: `MapPage` la cierra cuando su vehículo deja de estar en la flota.

**9. `GeofencesCubit` no cambia.** Es perezoso: si el conductor no tiene la sección y `MapPage` solo lo lee para el administrador, nunca se crea ni pide nada.

**10. La barra inferior asocia cada destino visible con su rama.** Las ramas del router siguen siendo cuatro y Alertas es la cuarta: para el conductor es el tercer destino. El contador no se muestra al conductor.

**11. Las pantallas leen `Access` del contexto (presentation).** `SessionScope` lo expone; `domain` y `data` no conocen el rol.

**12. Los requisitos de crear, editar y desactivar no se reescriben.** `roles` los limita al administrador en un solo lugar. Reescribirlos en `vehiculos` y `geocercas` repetiría la misma regla en unos diez requisitos.

## Risks / Trade-offs

- [La app nueva habla con un servidor sin `/me`] → No hay datos en vivo y se ve el aviso. Se despliega primero el servidor.
- [Un cambio de acceso descarta un formulario a medio llenar] → Es intencional: quien lo llenaba ya no puede guardarlo, o los datos son de otro acceso. Solo ocurre si el acceso cambió de verdad.
- [Recrear los cubits con el navegador dentro] → Las pantallas conservan su estado por sus claves globales. Un test cambia el acceso con pantallas abiertas y comprueba que ninguna use un cubit cerrado.
- [Una petición extra por conexión] → Es una consulta corta, y reconectar ya recarga las listas.
- [Entre el cambio y la reconexión pasan unos 5 s] → Mientras tanto el servidor ya rechaza lo que no corresponde.

## Migration Plan

1. Desplegar el backend con `GET /api/auth/me`. La app actual no lo usa, así que no le afecta.
2. Publicar esta versión de la app.
3. Recién entonces crear conductores reales.

Para volver atrás basta publicar la versión anterior: ignora los campos nuevos de la sesión guardada. Con ella, los conductores vuelven a tener el problema descrito en la propuesta.
