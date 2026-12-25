# Tasks

## 1. Conteo de la flota

- [x] 1.1 Crear `FleetSummary` en el dominio, con el conteo de vehículos que se ven y de los que están sin señal
- [x] 1.2 Probar 0, 1 y varios vehículos, con y sin señal, y los que no cuentan (desactivados y sin posición)

## 2. Encabezado del mapa

- [x] 2.1 Reemplazar el título "Mapa" por el resumen, escuchando el reloj y la conexión de la flota, con su etiqueta para lector de pantalla
- [x] 2.2 Texto en una línea con puntos suspensivos si no cabe, junto al botón de cerrar sesión

## 3. Pruebas

- [x] 3.1 Agregar a `test/app_test.dart` los casos de la spec: sin señal, todos con señal, sin conexión, paso del tiempo y sin vehículos
- [x] 3.2 Correr `dart format lib test`, `flutter analyze` y `flutter test`, y comprobar el encabezado con letra al 150 %

## 4. Verificación en simulador

- [x] 4.1 Abrir el mapa con la cuenta demo y comparar el encabezado con los marcadores y la lista
- [x] 4.2 Correr `openspec validate --all --strict`
