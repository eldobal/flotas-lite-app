import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../config.dart';
import '../session/session_manager.dart';

typedef Json = Map<String, dynamic>;

/// La conexión en vivo con el backend. Solo escucha: el servidor rechaza los mensajes de los clientes.
class LiveClient {
  /// [url] y [reconnectDelay] solo cambian en las pruebas.
  LiveClient(this._session, {String? url, this._reconnectDelay = const Duration(seconds: 5)})
    : _url = url ?? wsUrl;

  final SessionManager _session;
  final String _url;
  final Duration _reconnectDelay;
  final _positions = StreamController<Json>.broadcast();
  final _alerts = StreamController<Json>.broadcast();
  final _connected = StreamController<void>.broadcast();
  final _offline = ValueNotifier(false);

  StompClient? _client;

  Stream<Json> get positions => _positions.stream;
  Stream<Json> get alerts => _alerts.stream;

  /// Avisa en cada conexión. Lo que pasó sin conexión no se reenvía: hay que volver a pedirlo por HTTP.
  Stream<void> get onConnected => _connected.stream;

  /// true desde que falla la conexión hasta que se recupera.
  ValueListenable<bool> get offline => _offline;

  void start() {
    if (_client != null) return;
    // El paquete lee este mapa en cada conexión, así que basta con actualizarlo.
    final headers = <String, String>{};
    var rejected = false;
    late final StompClient client;
    bool stale() => !identical(_client, client);

    client = StompClient(
      config: StompConfig(
        url: _url,
        reconnectDelay: _reconnectDelay,
        stompConnectHeaders: headers,
        connectionTimeout: const Duration(seconds: 10),
        // El broker del backend no envía heartbeats; el ping detecta una conexión muerta.
        pingInterval: const Duration(seconds: 20),
        // No debe lanzar: una excepción aquí detendría los reintentos.
        beforeConnect: () async {
          try {
            if (rejected) await _session.refresh();
            headers['Authorization'] = 'Bearer ${await _session.freshToken()}';
            rejected = false;
          } catch (e) {
            debugPrint('Tiempo real sin token nuevo: ${e.runtimeType}');
          }
        },
        onConnect: (_) {
          if (stale()) return;
          client.subscribe(destination: '/topic/fleet', callback: (f) => _emit(_positions, f));
          client.subscribe(destination: '/topic/alerts', callback: (f) => _emit(_alerts, f));
          _offline.value = false;
          _connected.add(null);
        },
        // El servidor puede rechazar un token que aún no vence, por ejemplo si cambió su clave.
        onStompError: (_) => rejected = true,
        onWebSocketDone: () {
          if (!stale()) _offline.value = true;
        },
      ),
    );
    _client = client..activate();
  }

  void stop() {
    final client = _client;
    _client = null;
    _offline.value = false;
    client?.deactivate();
  }

  void _emit(StreamController<Json> target, StompFrame frame) {
    if (frame.body case final body?) target.add(jsonDecode(body) as Json);
  }
}
