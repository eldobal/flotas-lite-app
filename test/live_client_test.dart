import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flotas_lite_app/core/live/live_client.dart';
import 'package:flotas_lite_app/core/session/session_manager.dart';
import 'package:flotas_lite_app/core/session/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'session_test.dart' show FakeBackend, MemoryStorage;

/// Un servidor STOMP mínimo: acepta o rechaza cada CONNECT según su token.
class StompServer {
  StompServer._(this._http) {
    _http.transform(WebSocketTransformer()).listen((socket) {
      sockets.add(socket);
      socket.listen((data) {
        final frame = data as String;
        if (RegExp('receipt:(.*)').firstMatch(frame) case final receipt?) {
          socket.add('RECEIPT\nreceipt-id:${receipt.group(1)}\n\n\x00');
        }
        if (!frame.startsWith('CONNECT')) return;
        final token = RegExp('Authorization:(.*)').firstMatch(frame)?.group(1);
        tokens.add(token);
        if (accepts(token)) {
          socket.add('CONNECTED\nversion:1.2\n\n\x00');
        } else {
          socket.add('ERROR\nmessage:Token inválido\n\n\x00');
          socket.close();
        }
      });
    });
  }

  static Future<StompServer> start() async =>
      StompServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _http;
  final sockets = <WebSocket>[];

  /// El token de cada intento de conexión.
  final tokens = <String?>[];
  bool Function(String? token) accepts = (_) => true;

  String get url => 'ws://localhost:${_http.port}';

  void send(String topic, Object body) => sockets.last.add(
    'MESSAGE\ndestination:$topic\nsubscription:sub-0\nmessage-id:1\ncontent-type:application/json\n\n${jsonEncode(body)}\x00',
  );

  Future<void> close() => _http.close(force: true);
}

void main() {
  late StompServer server;
  late FakeBackend backend;
  late SessionManager session;
  late LiveClient live;
  late StreamIterator<void> connections;

  Future<void> connected() async =>
      expect(await connections.moveNext().timeout(const Duration(seconds: 5)), isTrue);

  Future<void> until(bool Function() condition) async {
    for (var i = 0; i < 500 && !condition(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(condition(), isTrue);
  }

  Future<void> logIn({Duration expiresIn = const Duration(hours: 1)}) async {
    final storage = MemoryStorage()
      ..saved = SessionTokens(
        access: 'access-1',
        refresh: 'refresh-1',
        expiresAt: DateTime.now().add(expiresIn),
      );
    session = SessionManager(Dio()..httpClientAdapter = backend, storage);
    await session.restore();
    live = LiveClient(session, url: server.url, reconnectDelay: const Duration(milliseconds: 20));
    connections = StreamIterator(live.onConnected);
  }

  setUp(() async {
    server = await StompServer.start();
    backend = FakeBackend();
  });
  tearDown(() async {
    live.stop();
    await connections.cancel();
    await server.close();
  });

  test('recibe posiciones, avisa del corte y se recupera sola', () async {
    await logIn();
    final positions = StreamIterator(live.positions);
    addTearDown(positions.cancel);
    final position = positions.moveNext();
    live.start();
    await connected();
    expect(live.offline.value, isFalse);
    server.send('/topic/fleet', {'vehicleId': 7});
    expect(await position.timeout(const Duration(seconds: 5)), isTrue);
    expect(positions.current, {'vehicleId': 7});

    server.accepts = (_) => false;
    await server.sockets.last.close();
    await until(() => live.offline.value);

    server.accepts = (_) => true;
    await connected();
    expect(live.offline.value, isFalse);
  });

  test('si el servidor rechaza un token vigente, lo renueva', () async {
    await logIn();
    server.accepts = (token) => token == 'Bearer access-2';
    live.start();
    await connected();
    expect(server.tokens, ['Bearer access-1', 'Bearer access-2']);
    expect(backend.refreshes, 1);
  });

  test('si no puede renovar, sigue intentando', () async {
    await logIn(expiresIn: const Duration(seconds: 30));
    backend.offlineOnRefresh = true;
    server.accepts = (token) => token == 'Bearer access-2';
    live.start();
    await until(() => backend.refreshes >= 3);
    expect(live.offline.value, isTrue);

    backend.offlineOnRefresh = false;
    await connected();
    expect(live.offline.value, isFalse);
  });

  test('al detenerla no vuelve a conectar', () async {
    await logIn();
    live.start();
    await connected();
    live.stop();
    await until(() => server.sockets.single.closeCode != null);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(server.tokens, hasLength(1));
    expect(live.offline.value, isFalse);
  });
}
