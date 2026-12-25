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

## Ver las pantallas sin backend

```bash
flutter widget-preview start
```

Abre cada pantalla en claro y oscuro con los datos de ejemplo de `lib/previews.dart`. Los mapas sí necesitan internet. La barra de navegación no aparece: para verla, corre la app. Los previews son para mirar: no tienen router, así que tocar algo que navega da un error.

## Estructura

```
lib/
  main.dart      crea las dependencias
  app.dart       idioma y router
  previews.dart  pantallas con datos de ejemplo para el Widget Previewer
  core/          lo compartido: tema, red, sesión, tiempo real, navegación, widgets
  features/
    auth/  vehicles/  geofences/  alerts/
      domain/        entidades e interfaz del repositorio
      data/          JSON y llamadas HTTP
      presentation/  cubits, páginas y widgets
```

El Cubit llama directo al repositorio: no hay use cases.

## Cambiar la app (SDD con OpenSpec)

`openspec/specs/` describe cómo se comporta la app hoy. Un cambio de comportamiento se acuerda ahí antes de escribir código:

1. `/openspec-propose "lo que quieres"` crea la propuesta en `openspec/changes/<nombre>/`.
2. Revisas la propuesta y la corriges.
3. `/openspec-apply-change` la implementa.
4. `/openspec-archive-change` la archiva y actualiza las specs.

Los comandos son de Claude Code. Para comprobar las specs a mano: `openspec validate --all --strict`.

## Lo que conviene saber

- **Sesión:** `SessionManager` es el único que renueva tokens. El backend cierra la sesión si un refresh token se vuelve a usar pasados 30 segundos, por eso HTTP y WebSocket comparten la misma renovación.
- **Tiempo real:** `LiveClient` mantiene una conexión mientras la app está visible. Al reconectar se vuelven a pedir los vehículos, las geocercas, las alertas y el historial abierto, porque el servidor no reenvía lo perdido.
- **Swagger:** los campos que muestra para crear y editar geocercas son los de vehículos (`Create` y `Update` se llaman igual en los dos módulos). Los correctos están en `GeofenceRequests.java`.
- **Mapas:** usa los servidores públicos de OpenStreetMap, que [no son para apps en producción](https://operations.osmfoundation.org/policies/tiles). Antes de publicar, contrata un proveedor y cambia la URL en `lib/core/widgets/app_map.dart`.
