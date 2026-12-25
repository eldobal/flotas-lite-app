# Tasks

## 1. Regla de sin señal

- [x] 1.1 Agregar a `Vehicle` la regla `silenceAt(now)` con el umbral de 5 minutos, y probar en 4:59, 5:00 y 5:01, y sin posición o desactivado
- [x] 1.2 Probar que un vehículo desactivado nunca cuenta como sin señal

## 2. Reloj de la flota

- [x] 2.1 Agregar a `FleetCubit` un `ValueListenable<SignalClock>` (hora y conexión) que avance cada 30 s y se cancele en `close()`, con un reloj inyectable para las pruebas
- [x] 2.2 Exponer el estado de `LiveClient.offline` a las pantallas que muestran el aviso, con la prueba del texto "Sin datos"

## 3. Pantallas

- [x] 3.1 Agregar `MapColors.noSignal` y mostrar el marcador sin señal en gris, sin rojo aunque supere el límite, con su etiqueta para lector de pantalla
- [x] 3.2 En la lista de vehículos, mostrar el aviso en lugar de la velocidad y ocultar la barra
- [x] 3.3 En `VehicleSummary` (mapa y detalle), mostrar el aviso en lugar de la velocidad, junto a la hora

## 4. Pruebas

- [x] 4.1 Agregar a `test/app_test.dart` los escenarios de `vehiculos` y `mapa` con reloj falso, incluido el aviso que aparece sin posición nueva
- [x] 4.2 Correr `dart format lib test`, `flutter analyze` y `flutter test`

## 5. Verificación en simulador

- [x] 5.1 Levantar una copia aislada del backend (otro proyecto de compose y otro puerto, perfil `demo`), dejar correr las rutas un minuto, recrear su API con `APP_SIMULATOR_ENABLED=false` y esperar más de 5 minutos; comprobar lista, mapa, resumen y detalle, y sin conexión con la API detenida
- [x] 5.2 Volver a encender el simulador y comprobar que los avisos desaparecen al llegar posiciones nuevas
- [x] 5.3 Correr `openspec validate --all --strict`

## 6. Formato del tiempo sin señal

- [x] 6.1 Cambiar el texto a minutos, horas y días, con singular para 1 día, en `core/format.dart`
- [x] 6.2 Probar los límites: 59 min 59 s, 1 h, 23 h 59 min, 24 h, 49 h y el resumen sin conexión
- [x] 6.3 Probar en `test/app_test.dart` que la lista pasa de horas a días sin recargar
- [x] 6.4 Ajustar las specs `vehiculos` y `mapa` y los documentos a las unidades nuevas
