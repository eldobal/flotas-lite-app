# Tasks

## 1. Deslizado común

- [x] 1.1 Sacar el deslizado de `map_page.dart` a `core/widgets`, con zoom; verificar que los tests del mapa principal siguen pasando

## 2. Seguir en el detalle

- [x] 2.1 Tocar el marcador acerca un nivel y sigue al vehículo; verificar con un test el centrado, el zoom y una posición nueva
- [x] 2.2 Arrastrar el mapa detiene el seguimiento; verificar con un test que la cámara no se mueve después, ni antes de tocar el marcador

## 3. Verificación

- [x] 3.1 `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 3.2 En el simulador, abrir el detalle de un vehículo en marcha, tocar su marcador, ver que lo sigue y que al arrastrar lo suelta
