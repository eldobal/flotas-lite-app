# Tasks

## 1. Sesión

- [x] 1.1 Agregar `Access` y guardarlo con los tokens; verificar en `test/session_test.dart` login y renovación con rol, sesión guardada sin rol (administrador), rol desconocido (conductor) y que se recupera al abrir la app
- [x] 1.2 Agregar `syncAccess()` y avisar cuando cambia el acceso; verificar que un acceso igual no avisa, que un 401 provoca una sola renovación, que una renovación simultánea no pierde el refresh token nuevo y que cerrar sesión durante la consulta no la revive

## 2. Conexión en vivo

- [x] 2.1 Hacer que el servidor falso de `test/live_client_test.dart` registre las suscripciones y pueda rechazarlas y cerrar la conexión; verificar que los tests actuales siguen pasando
- [x] 2.2 Consultar el acceso al conectar y suscribirse según el rol; verificar los temas de administrador, conductor con vehículo y conductor sin vehículo, y que un cambio de vehículo durante un corte usa solo el nuevo
- [x] 2.3 Reintentar la consulta cada 5 s y numerar las conexiones; verificar 500, 500 y 200, fallo de red, y una respuesta tardía de una conexión cortada sin suscripciones repetidas
- [x] 2.4 Renovar solo si se rechaza el token al conectar; verificar 5 cortes sin ninguna renovación, un token rechazado que sí renueva y una cuenta desactivada que termina en el inicio de sesión

## 3. Navegación y datos

- [x] 3.1 Exponer `Access` desde `SessionScope`, recrear los datos y volver al mapa cuando cambia; verificar en `test/app_test.dart` el cambio de vehículo con el detalle abierto mediante `push`, también si falla la carga, y que una reconexión sin cambios conserva un formulario abierto
- [x] 3.2 Mostrar las secciones según el rol y proteger las rutas de administración; verificar que "Alertas" abre las alertas para el conductor y que las cinco rutas del escenario "Ruta directa" llevan al mapa
- [x] 3.3 Verificar los pasos de administrador a conductor con el editor de geocercas abierto, y de conductor a administrador, sin errores de cubits cerrados

## 4. Pantallas

- [x] 4.1 Mapa: sin geocercas para el conductor, mensaje sin vehículo y cierre del resumen si su vehículo ya no está; verificar además que no se pide `/api/geofences`, ni al entrar ni al reconectar
- [x] 4.2 Vehículos: sin crear, editar, desactivar ni reactivar para el conductor, y mensaje sin vehículo; verificar que conserva historial y viajes, y que un fallo de red muestra el error y no ese mensaje
- [x] 4.3 Alertas: solo lectura para el conductor, con "Pendiente" y sin contador; verificar que al tocar una alerta se abre el detalle
- [x] 4.4 Agregar a `lib/previews.dart` las pantallas del conductor con y sin vehículo; verificar en `test/previews_test.dart` que caben con letra al 150 %

## 5. Integración

- [x] 5.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 5.2 En el simulador, con una copia aislada del backend que incluya `GET /api/auth/me`, entrar como administrador y comprobar que nada cambió
- [x] 5.3 En el mismo entorno, entrar como conductor sin vehículo, asignarle uno, cambiárselo con la app abierta y en segundo plano, pasarlo a administrador y desactivarlo; comprobar en cada paso lo que se ve y las suscripciones que recibe el servidor
