# Tasks

## 1. Centrar y seguir al seleccionado

- [x] 1.1 En `map_page.dart`, centrar el vehículo tocado sobre la hoja según su alto medido; verificar con un test que toque un marcador y compruebe posición y zoom, también al 150 %
- [x] 1.2 Seguir al vehículo con la hoja abierta; verificar con un test que una posición nueva lo deja centrado y que, cerrada la hoja, la cámara no se mueve

## 2. Verificación

- [x] 2.1 `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 2.2 En el simulador, con la barra inferior real, tocar SIM-002 y SIM-003 y comprobar que quedan centrados sobre la hoja y que se siguen si se mueven

## 3. Deslizado

- [x] 3.1 Deslizar el mapa 500 ms con curva easeOut al centrar y al seguir; verificar con un test que a 100 ms el mapa aún no está centrado y a 500 ms sí
- [x] 3.2 Verificar en el simulador con SIM-002 que el mapa se desliza y no salta
