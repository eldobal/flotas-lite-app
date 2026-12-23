import 'package:flutter/foundation.dart';

const _defined = String.fromEnvironment('API_URL');

/// URL del backend, sin barra final. Se cambia con `--dart-define=API_URL=...`.
final String apiUrl = _resolve();

/// El mismo servidor, por WebSocket: http -> ws, https -> wss.
final String wsUrl = '${apiUrl.replaceFirst('http', 'ws')}/ws';

String _resolve() {
  if (kReleaseMode && !_defined.startsWith('https://')) {
    throw StateError('En release hay que compilar con --dart-define=API_URL=https://...');
  }
  if (_defined.isNotEmpty) return _defined;
  // En el emulador Android, localhost es el propio emulador; 10.0.2.2 es el Mac.
  return defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8080'
      : 'http://localhost:8080';
}
