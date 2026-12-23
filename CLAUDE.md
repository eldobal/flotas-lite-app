# Flotas Lite (app Flutter)

Cliente de `../flotas-lite` (Spring Boot). Contexto y comandos en README.md.

## Comandos
- `flutter analyze && flutter test --reporter=compact`
- `dart format lib test` (ancho 100, en analysis_options.yaml)

## Reglas
- Features en `lib/features/<nombre>/{domain,data,presentation}`. Cubit → repositorio, sin use cases.
- `domain` no importa Dio ni `data`. El JSON se traduce solo en `data/`.
- Los repositorios lanzan `ApiException` (envolver las llamadas en `apiCall`).
- Listas: extender `ListCubit`. Envíos y acciones: `SubmitCubit`.
- Solo `SessionManager` renueva tokens. Un refresh token usado dos veces cierra la sesión en el backend.
- `beforeConnect` en `LiveClient` no puede lanzar: detendría los reintentos.
- GeoJSON (`[lng, lat]`, anillo cerrado) solo en `geofences/data/geo_json.dart`.
- Material se importa de `package:material_ui/material_ui.dart`, no de `package:flutter/material.dart`.
- Sobre el mapa se usan `MapColors`, no el tema: el mapa es claro también en modo oscuro.
- El contrato es el código Java, no el Swagger (los esquemas de geocercas salen mal).
- Textos de la interfaz y comentarios en español.
