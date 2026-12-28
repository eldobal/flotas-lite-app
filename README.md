# Flotas Lite

[![Pruebas](https://github.com/eldobal/flotas-lite-app/actions/workflows/pruebas.yml/badge.svg?branch=main)](https://github.com/eldobal/flotas-lite-app/actions/workflows/pruebas.yml)
![Flutter 3.50+](https://img.shields.io/badge/Flutter-3.50%2B-02569B?logo=flutter)
![Android e iOS](https://img.shields.io/badge/plataformas-Android%20%7C%20iOS-00704A)

App Flutter para seguir una flota de vehículos en vivo y administrarla: posiciones en el mapa, viajes, geocercas y alertas. Es el cliente de [flotas-lite](https://github.com/eldobal/flotas-lite), una API en Spring Boot con PostGIS y WebSocket.

<p align="center">
  <img src="docs/capturas/demo.gif" width="280" alt="Demo: los vehículos se mueven en el mapa, uno entra a una geocerca, otro sale y supera su límite, y llegan las alertas">
</p>

<p align="center"><sub>Datos simulados, con el movimiento acelerado.</sub></p>

| Mapa en vivo | Vehículos | Recorrido de un viaje | Alertas |
|:---:|:---:|:---:|:---:|
| <img src="docs/capturas/mapa.jpg" width="200" alt="Mapa de Santiago con dos vehículos, uno en rojo por exceso de velocidad, y una geocerca"> | <img src="docs/capturas/vehiculos.jpg" width="200" alt="Lista de vehículos con su patente y su velocidad actual"> | <img src="docs/capturas/recorrido.jpg" width="200" alt="Recorrido de un viaje en el mapa, con controles para avanzar y retroceder"> | <img src="docs/capturas/alertas.jpg" width="200" alt="Alertas pendientes: sin señal, exceso de velocidad y salida de una geocerca"> |

<sub>Pantallas de la app con los datos de ejemplo de <code>lib/previews.dart</code>.</sub>

**Contenido:** [Funciones](#funciones) · [Inicio rápido](#inicio-rápido) · [Configuración](#configuración) · [Arquitectura](#arquitectura) · [Desarrollo](#desarrollo) · [Publicarla](#publicarla)

## Funciones

- **Mapa en vivo:** cada vehículo se mueve al llegar su posición. Se ve en rojo si supera su límite de velocidad y en gris si lleva más de 5 minutos sin señal.
- **Vehículos:** crear, editar, desactivar y reactivar, con la clave de su GPS y su historial de posiciones.
- **Viajes:** kilómetros, viajes y paradas de cada día, hasta 29 días atrás. Cada viaje se puede recorrer paso a paso en el mapa.
- **Geocercas:** zonas dibujadas sobre el mapa que avisan cuando un vehículo entra o sale.
- **Alertas:** geocercas, exceso de velocidad y pérdida de señal, en tiempo real. Se reconocen de a una o todas juntas. Si un GPS estuvo sin conexión, muestran cuándo pasó y cuándo llegó el aviso.
- **Usuarios:** crear conductores y administradores, asignarles un vehículo, desactivarlos y restablecer su clave. Cada persona cambia la suya desde el menú Cuenta.
- **Sesión segura:** tokens en Keychain (iOS) o Keystore (Android), con renovación automática.
- **Conexión inestable:** la app se reconecta sola y vuelve a pedir lo que se perdió durante el corte.
- **Tema claro y oscuro**, según el teléfono.

### Roles

El servidor decide los permisos; la app muestra solo lo que corresponde a cada rol.

| | Administrador | Conductor |
|---|:---:|:---:|
| Mapa, vehículos, viajes y alertas | Toda la flota | Solo su vehículo |
| Crear, editar y desactivar vehículos | Sí | No |
| Ver y administrar geocercas | Sí | No |
| Reconocer alertas | Sí | No |
| Ver y administrar usuarios | Sí | No |
| Cambiar su propia clave | Sí | Sí |

## Inicio rápido

Necesitas [Flutter](https://docs.flutter.dev/get-started/install) 3.50 o superior, Docker y un simulador de iOS o un emulador de Android.

**1. Levanta el backend** con vehículos simulados en movimiento:

```bash
git clone https://github.com/eldobal/flotas-lite.git
cd flotas-lite
export JWT_SECRET=$(openssl rand -base64 32)
export DEMO_PASSWORD=$(openssl rand -hex 12)
SPRING_PROFILES_ACTIVE=demo docker compose up -d --build
echo "Contraseña: $DEMO_PASSWORD"
```

**2. Corre la app**, desde la carpeta donde clonas tus proyectos:

```bash
git clone https://github.com/eldobal/flotas-lite-app.git
cd flotas-lite-app
flutter pub get
flutter run
```

**3. Inicia sesión** con `demo@flotas.dev` y la contraseña que mostró el paso 1. Es una cuenta de administrador.

Para otras formas de correr el backend, consulta [su README](https://github.com/eldobal/flotas-lite#readme).

## Configuración

Se define al compilar o correr, con `--dart-define`:

| Variable | Para qué | Por defecto |
|---|---|---|
| `API_URL` | URL del backend, sin barra final | El puerto 8080 de tu equipo |
| `MAP_TILES` | URL de las imágenes del mapa | Servidores públicos de OpenStreetMap |
| `MAP_ATTRIBUTION` | Crédito que exige el proveedor del mapa | `© OpenStreetMap contributors` |

`API_URL` depende de dónde corre la app:

| Dónde corre | URL |
|---|---|
| Simulador iOS | `http://localhost:8080` (por defecto) |
| Emulador Android | `http://10.0.2.2:8080` (por defecto) |
| Teléfono físico | `http://<IP de tu equipo>:8080` |

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:8080
```

> [!NOTE]
> El `docker-compose.yml` del backend publica el puerto solo en `127.0.0.1`, así que un teléfono físico no puede entrar. Publícalo también en la red local o corre el backend con `./run.sh`.

## Arquitectura

```mermaid
flowchart LR
  UI["Páginas y widgets"] --> Cubit --> Repo["Repositorio"]
  Repo -->|HTTP| Dio
  Repo -->|tiempo real| Live["LiveClient"]
  Dio --> Session["SessionManager<br/>(tokens)"]
  Live --> Session
  Dio --> API["flotas-lite<br/>(Spring Boot)"]
  Live -->|STOMP sobre WebSocket| API
```

Cada función se divide en `domain`, `data` y `presentation`. El Cubit llama directo al repositorio: no hay use cases.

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

| Área | Paquete |
|---|---|
| Estado | `flutter_bloc` (Cubit) |
| Navegación | `go_router` |
| HTTP | `dio` |
| Tiempo real | `stomp_dart_client` |
| Mapas | `flutter_map` con OpenStreetMap |
| Tokens | `flutter_secure_storage` |
| Pruebas | `flutter_test` y `mocktail` |

### Decisiones que conviene conocer

- **Sesión:** `SessionManager` es el único que renueva tokens. El backend cierra la sesión si un refresh token se vuelve a usar pasados 30 segundos, por eso HTTP y WebSocket comparten la misma renovación.
- **Tiempo real:** `LiveClient` mantiene una conexión mientras la app está visible. Al reconectar se vuelven a pedir los vehículos, las geocercas, las alertas y el historial abierto, porque el servidor no reenvía lo perdido.

## Desarrollo

### Pruebas

Estas comprobaciones también corren en cada pull request:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

### Ver las pantallas sin backend

```bash
flutter widget-preview start
```

Abre cada pantalla en claro y oscuro con los datos de ejemplo de `lib/previews.dart`. Los mapas sí necesitan internet. Los previews son para mirar: no tienen barra de navegación ni router, así que tocar algo que navega da un error.

### Cambiar el comportamiento

[`openspec/specs/`](openspec/specs) describe cómo se comporta la app hoy. Un cambio de comportamiento se acuerda ahí, con [OpenSpec](https://github.com/Fission-AI/OpenSpec), antes de escribir código:

1. `/openspec-propose "lo que quieres"` crea la propuesta en `openspec/changes/<nombre>/`.
2. Revisas la propuesta y la corriges.
3. `/openspec-apply-change` la implementa.
4. `/openspec-archive-change` la archiva y actualiza las specs.

Los comandos son de Claude Code. Para comprobar las specs a mano: `openspec validate --all --strict`. Las reglas del código están en [CLAUDE.md](CLAUDE.md).

## Publicarla

1. **Mapa:** los servidores públicos de OpenStreetMap [no son para apps en producción](https://operations.osmfoundation.org/policies/tiles). Contrata un proveedor (MapTiler, Stadia, Thunderforest...) y copia su URL y su texto de crédito. La clave queda dentro de la app: limítala a la app en el panel del proveedor.
2. **Firma de Android:** crea la clave una sola vez y guarda una copia segura. Sin ella no podrás actualizar la app publicada:

   ```bash
   keytool -genkey -v -keystore ~/flotas-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias flotas
   ```

   Después crea `android/key.properties`, que git ignora:

   ```properties
   storeFile=/Users/TU_USUARIO/flotas-release.jks
   storePassword=...
   keyAlias=flotas
   keyPassword=...
   ```

   Sin ese archivo, el release se firma con la clave de depuración, que las tiendas rechazan.
3. **Compilar:** en release, `API_URL` debe empezar con `https://`. Si no, la app no arranca.

   ```bash
   flutter build appbundle \
     --dart-define=API_URL=https://api.ejemplo.cl \
     --dart-define="MAP_TILES=https://PROVEEDOR/{z}/{x}/{y}.png?key=CLAVE" \
     --dart-define="MAP_ATTRIBUTION=© PROVEEDOR © OpenStreetMap contributors"
   ```

## Licencia

[MIT](LICENSE) © 2026 Sebastian Baldovinos
