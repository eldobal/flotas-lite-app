# Tasks

## 1. Alertas al día

- [x] 1.1 Leer `occurredAt` y mostrarlo, con "Llegó a las…" desde 5 minutos de diferencia; verificar en `test/models_test.dart` y `test/app_test.dart` los tres escenarios de "Hora de la alerta"
- [x] 1.2 Hacer que la copia reconocida gane siempre; verificar en `test/cubits_test.dart` la llegada en vivo y durante una carga, y en `test/app_test.dart` el contador y la vista del conductor

## 2. Menú Cuenta y clave propia

- [x] 2.1 Reemplazar `LogoutButton` por el menú "Cuenta"; verificar que "Usuarios" no aparece para el conductor y que cerrar sesión funciona en todas las secciones
- [x] 2.2 Agregar la regla de clave a `core/validators.dart`; verificar 11 y 12 caracteres, 73 letras y 37 eñes
- [x] 2.3 Agregar "Cambiar clave"; verificar los cinco escenarios, y que el aviso se ve en el inicio de sesión aunque la conexión en vivo se corte primero

## 3. Usuarios

- [x] 3.1 Crear `domain` y `data` de `users`; verificar en `test/repositories_test.dart` las cuatro peticiones, un 409 y el mensaje traducido de la cuenta propia
- [x] 3.2 Agregar la lista y sus rutas; verificar los estados de carga, error y desactivado, y que un conductor termina en el mapa en las tres rutas
- [x] 3.3 Agregar el formulario; verificar crear, editar, pasar a administrador sin vehículo, un vehículo desactivado ya asignado, correo repetido y sin conexión
- [x] 3.4 Agregar desactivar, reactivar y restablecer la clave; verificar confirmar, cancelar y error 500
- [x] 3.5 Agregar las pantallas nuevas a `lib/previews.dart`; verificar en `test/previews_test.dart` que caben con letra al 150 %

## 4. Integración

- [x] 4.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 4.2 En el simulador, con una copia aislada del backend: crear un conductor con vehículo, entrar con él, cambiarle la clave, desactivarlo, y reconocer una alerta desde otra sesión comprobando que desaparece sola
