# Design

## Context

Ver proposal.md, sección Why. Lo que condiciona el diseño:

- **`/api/auth/me` no dice quién es la persona**, solo su rol y su vehículo. La app no puede reconocer la cuenta propia en la lista de usuarios.
- **Cambiar una clave invalida los tokens y cierra la conexión en vivo** de esa cuenta en el mismo momento.
- **El reconocimiento llega por el mismo tema que la alerta**, con el mismo `id` y con `acknowledgedAt`.
- **`AlertsCubit._byDate` se queda con la última copia repetida**: hoy la copia pendiente que ya estaba en la lista le ganaría al reconocimiento que llega.

## Goals / Non-Goals

**Goals:**
- Reutilizar `ListCubit`, `SubmitCubit` y los formularios existentes.

**Non-Goals:**
- Repetir en la app las reglas del servidor sobre la cuenta propia.

## Decisions

**1. Feature nueva `users` con las tres capas.** `domain`: `AppUser` y `UserRepository`. `data`: modelo y `UserRepositoryImpl`. `presentation`: `UsersCubit` (extiende `ListCubit`), lista y formulario. El rol se guarda como `isAdmin`, igual que en `Access`.

**2. `UsersCubit` vive en `SessionScope`, pero se crea solo al usarse y no carga por su cuenta.** La lista se pide cada vez que se abre su pantalla y no en cada inicio de sesión. Alternativa descartada: un `ShellRoute` propio; crea otro navegador, y la lista quedaría sin la flecha de volver.

**3. Menú "Cuenta" en lugar de una quinta sección.** Con cinco destinos la barra inferior queda apretada, y los usuarios se gestionan pocas veces. Reemplaza a `LogoutButton` en las mismas pantallas.

**4. Los límites de la cuenta propia los decide el servidor.** Responde 409 y la app muestra su mensaje. Excepción: al restablecer la clave propia, su mensaje nombra un endpoint, así que ese 409 se traduce en `UserRepositoryImpl`. Alternativa descartada: agregar el id a `/api/auth/me`; obligaría a cambiar el backend para esconder un botón.

**5. Tras cambiar la clave propia, la app cierra su sesión.** `AuthRepository.changePassword` hace el PUT y después llama a `SessionManager.logout()`. Si la conexión en vivo se corta antes y la renovación recibe 401, el resultado es el mismo: el inicio de sesión. El aviso se muestra con el `ScaffoldMessenger` tomado antes de enviar, porque la pantalla ya no existe al terminar. La petición usa el Dio con interceptor; un token vencido se renueva y el servidor no cuenta un intento.

**6. Una alerta reconocida siempre gana.** Reconocer no se puede deshacer, así que `_byDate` conserva la copia con `acknowledgedAt` sin importar el orden. Cubre la llegada en vivo y la que ocurre durante una carga.

**7. `Alert.occurredAt` cae a `createdAt` si falta**, en `AlertModel`. El orden de la lista no cambia: por `id`, que es el de llegada y el que usa el servidor.

**8. La regla de la clave va en `core/validators.dart`:** 12 caracteres sin contar espacios de los extremos y 72 bytes en UTF-8, como el servidor.

## Risks / Trade-offs

- [La app nueva habla con un servidor sin `occurredAt` ni avisos de reconocimiento] → Funciona como hoy; no hay orden obligatorio de despliegue.
- [Una app antigua recibe el aviso de reconocimiento] → Conserva su copia pendiente, como hoy, y se corrige al recargar.
- [Si se pierde la respuesta al cambiar la clave propia, no se sabe si cambió] → La conexión en vivo se cierra y la app termina en el inicio de sesión; la persona prueba con la nueva.
- [Cerrar sesión queda a un toque más] → A cambio hay un lugar para las acciones de la cuenta.
