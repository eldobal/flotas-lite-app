# Tasks

## 1. Implementación

- [x] 1.1 Guardar en `AlertsCubit` si la carga llegó al máximo, con el 500 en una sola constante; verificar en `test/cubits_test.dart` con 500, 499, después de reconocer, con alertas en vivo y con una recarga fallida
- [x] 1.2 Mostrar el aviso en "Pendientes"; verificar en `test/app_test.dart` que se ve sin desplazar, que no aparece en "Todas" y que desaparece al recargar con menos de 500
- [x] 1.3 Verificar en `test/app_test.dart` que el aviso y "Reconocer todas" caben con letra al 150 %

## 2. Integración

- [x] 2.1 Correr `dart format lib test`, `flutter analyze`, `flutter test` y `openspec validate --all --strict` sin errores
- [x] 2.2 En el simulador, ver el aviso en claro y oscuro con más de 500 pendientes, sin reconocer ninguna
