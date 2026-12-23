# Flotas Lite

App Flutter (Android e iOS) para seguir una flota en vivo. Es el cliente de [flotas-lite](../flotas-lite), el backend en Spring Boot.

Muestra los vehículos en el mapa en tiempo real y permite gestionar vehículos, geocercas y alertas.

## Correrla

Necesitas Flutter 3.50 o superior y el backend en marcha. Para tener vehículos en movimiento, arráncalo con el perfil `demo`.

```bash
flutter run
```

En debug, la app busca el backend en el puerto 8080 de tu equipo. Para usar otra dirección:

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:8080
```

| Dónde corre | URL |
|---|---|
| Simulador iOS | `http://localhost:8080` (por defecto) |
| Emulador Android | `http://10.0.2.2:8080` (por defecto) |
| Teléfono físico | `http://<IP de tu equipo>:8080` |

**Teléfono físico:** el `docker-compose.yml` del backend publica el puerto solo en `127.0.0.1`, así que un teléfono no puede entrar. Hay que publicarlo también en la red local o correr el backend con `./run.sh`.

**Release:** exige una URL `https://`. Sin ella, la app no arranca:

```bash
flutter build apk --dart-define=API_URL=https://api.ejemplo.cl
```

## Tests

```bash
flutter analyze && flutter test
```

## Estructura

```
lib/
  main.dart      crea las dependencias
  app.dart       tema, idioma y router
  core/          lo compartido: red, sesión, tiempo real, navegación, widgets
  features/
    auth/  vehicles/  geofences/  alerts/
      domain/        entidades e interfaz del repositorio
      data/          JSON y llamadas HTTP
      presentation/  cubits, páginas y widgets
```

El Cubit llama directo al repositorio: no hay use cases.

## Lo que conviene saber

- **Sesión:** `SessionManager` es el único que renueva tokens. El backend cierra la sesión si un refresh token se usa dos veces, por eso HTTP y WebSocket comparten la misma renovación.
- **Tiempo real:** `LiveClient` mantiene una conexión mientras la app está visible. Al reconectar se vuelve a pedir todo por HTTP, porque el servidor no reenvía lo perdido.
- **Swagger:** los campos que muestra para crear y editar geocercas son los de vehículos (`Create` y `Update` se llaman igual en los dos módulos). Los correctos están en `GeofenceRequests.java`.
- **Mapas:** usa los servidores públicos de OpenStreetMap, que [no son para apps en producción](https://operations.osmfoundation.org/policies/tiles). Antes de publicar, contrata un proveedor y cambia la URL en `lib/core/widgets/app_map.dart`.
