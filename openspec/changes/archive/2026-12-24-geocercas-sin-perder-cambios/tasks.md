# Tasks

## 1. Datos al día

- [x] 1.1 Agregar `onReconnected` al repositorio de geocercas y a sus versiones falsas en `test/fakes.dart` y `lib/previews.dart`, y recargar desde `GeofencesCubit`; verificar en `test/cubits_test.dart` que una reconexión vuelve a pedir la lista, y actualizar el README
- [x] 1.2 Reactivar con la versión del servidor; verificar en `test/cubits_test.dart` que el borde cambiado por otra persona se conserva y que sin conexión no se envía nada

## 2. Editor

- [x] 2.1 Recordar el intento sin respuesta y revisar la lista antes de reintentar; verificar los cinco escenarios de "Reintentar sin duplicar" en `test/cubits_test.dart`, y el flujo completo en `test/app_test.dart`
- [x] 2.2 Preguntar antes de descartar el dibujo; verificar en `test/app_test.dart` cancelar, descartar, salir sin cambios y guardar, y que una recarga no altera el dibujo en curso

## 3. Integración

- [x] 3.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 3.2 En el simulador, con una copia aislada del backend, cortar la respuesta de una creación y reintentar, y comprobar en la base que hay una sola geocerca; probar también el gesto de volver con un dibujo a medias
