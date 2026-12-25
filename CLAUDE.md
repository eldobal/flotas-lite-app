# Flotas Lite (app Flutter)

Cliente de `../flotas-lite` (Spring Boot). Contexto y comandos en README.md.

## Comandos
- `flutter analyze && flutter test --reporter=compact`
- `dart format lib test` (ancho 100, en analysis_options.yaml)

## Desarrollo guiado por specs (OpenSpec)
- `openspec/specs/` dice cómo se comporta la app hoy. Léela antes de cambiar comportamiento.
- Todo cambio de comportamiento empieza con `/openspec-propose` y espera la revisión del usuario antes de escribir código. Después, `/openspec-apply-change` y `/openspec-archive-change`.
- Si el código no cumple una spec, corregirlo es un arreglo y no necesita propuesta. Tampoco los refactors ni las dependencias.
- Contexto y reglas para los artefactos: `openspec/config.yaml`.
- Antes de cerrar un cambio: `openspec validate --all --strict`, `flutter analyze` y `flutter test`.

## Reglas
- Features en `lib/features/<nombre>/{domain,data,presentation}`. Cubit → repositorio, sin use cases.
- `domain` no importa Dio ni `data`. El JSON se traduce solo en `data/`.
- Los repositorios lanzan `ApiException` (envolver las llamadas en `apiCall`).
- Listas: extender `ListCubit`. Envíos y acciones: `SubmitCubit`.
- Solo `SessionManager` renueva tokens. Un refresh token usado otra vez pasados 30 segundos cierra la sesión en el backend.
- `beforeConnect` en `LiveClient` no puede lanzar: detendría los reintentos.
- GeoJSON (`[lng, lat]`, anillo cerrado) solo en `geofences/data/geo_json.dart`.
- Material se importa de `package:material_ui/material_ui.dart`, no de `package:flutter/material.dart`.
- Sobre el mapa se usan `MapColors`, no el tema: el mapa es claro también en modo oscuro.
- El contrato es el código Java, no el Swagger (los esquemas de geocercas salen mal).
- Textos de la interfaz y comentarios en español.
