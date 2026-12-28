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
        if (frame.startsWith('SUBSCRIBE')) {
          final topic = RegExp('destination:(.*)').firstMatch(frame)!.group(1)!;
          subscriptions.add((sockets.indexOf(socket), topic));
          if (forbidden.contains(topic)) {
            socket.add('ERROR\nmessage:No tienes permiso\n\n\x00');
            _drop(socket);
          }
        }
        // El cliente pudo enviarlo antes de saber del cierre: ya no se puede responder.
        if (_dropped.contains(socket)) return;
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
          _drop(socket);
        }
      });
    });
  }

  static Future<StompServer> start() async =>
      StompServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _http;
  final sockets = <WebSocket>[];

  /// Las que cerró el servidor: [WebSocket.readyState] sigue abierto hasta que responde el cliente.
  final _dropped = <WebSocket>{};

  /// El token de cada intento de conexión.
  final tokens = <String?>[];
  bool Function(String? token) accepts = (_) => true;

  /// Qué tema se pidió y en qué conexión, contando desde 0.
  final subscriptions = <(int, String)>[];
  final forbidden = <String>{};

  String get url => 'ws://localhost:${_http.port}';

  void send(String topic, Object body) => sockets.last.add(
    'MESSAGE\ndestination:$topic\nsubscription:sub-0\nmessage-id:1\ncontent-type:application/json\n\n${jsonEncode(body)}\x00',
  );

  Future<void> _drop(WebSocket socket, [int? code, String? reason]) {
    _dropped.add(socket);
    return socket.close(code, reason);
  }

  /// Corta la última conexión.
  Future<void> drop([int? code, String? reason]) => _drop(sockets.last, code, reason);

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
    await server.drop();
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

  test('cada rol escucha solo sus temas', () async {
    for (final (user, topics) in [
      ({'role': 'ADMIN'}, ['/topic/fleet', '/topic/alerts']),
      (
        {'role': 'DRIVER', 'vehicleId': 7},
        ['/topic/vehicles/7/positions', '/topic/vehicles/7/alerts'],
      ),
      ({'role': 'DRIVER', 'vehicleId': null}, <String>[]),
    ]) {
      backend.user = user;
      server.subscriptions.clear();
      await logIn();
      live.start();
      await connected();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(server.subscriptions.map((s) => s.$2), topics);
      expect(live.offline.value, isFalse);
      live.stop();
    }
  });

  test('si el servidor cierra porque cambió el acceso, escucha el nuevo sin renovar', () async {
    backend.user = {'role': 'DRIVER', 'vehicleId': null};
    await logIn();
    live.start();
    await connected();

    for (final (user, topics) in [
      ({'role': 'DRIVER', 'vehicleId': 7}, ['vehicles/7/positions', 'vehicles/7/alerts']),
      ({'role': 'DRIVER', 'vehicleId': 9}, ['vehicles/9/positions', 'vehicles/9/alerts']),
      ({'role': 'ADMIN', 'vehicleId': null}, ['fleet', 'alerts']),
    ]) {
      server.subscriptions.clear();
      backend.user = user;
      await server.drop(1008, 'acceso cambiado');
      await connected();
      await until(() => server.subscriptions.length == 2);
      expect(server.subscriptions.map((s) => s.$2), topics.map((t) => '/topic/$t'));
    }
    expect(backend.refreshes, 0);
    expect(server.tokens.toSet(), {'Bearer access-1'});
  });

  test('si no logra saber el acceso, avisa, no escucha y vuelve a preguntar', () async {
    backend.meStatus.addAll([500, 0, 500]);
    await logIn();
    var sawOffline = false;
    live.offline.addListener(() => sawOffline |= live.offline.value);
    backend.user = {'role': 'DRIVER', 'vehicleId': 7};
    live.start();
    await until(() => backend.asked == 3);
    expect(server.subscriptions, isEmpty);
    await connected();
    await until(() => server.subscriptions.length == 2);
    expect(sawOffline, isTrue);
    expect(live.offline.value, isFalse);
    expect(backend.asked, 4);
    expect(server.sockets, hasLength(1));
  });

  test('la respuesta de una conexión que ya se cortó no duplica suscripciones', () async {
    backend.holdMe = Completer();
    await logIn();
    live.start();
    await until(() => backend.asked == 1);
    await server.drop();
    await until(() => backend.asked == 2);
    backend.holdMe!.complete();
    await connected();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(server.subscriptions, [(1, '/topic/fleet'), (1, '/topic/alerts')]);
  });

  test('cinco cortes seguidos no renuevan los tokens', () async {
    await logIn(expiresIn: const Duration(minutes: 10));
    live.start();
    await connected();
    for (var i = 0; i < 5; i++) {
      await server.drop();
      await connected();
    }
    expect(backend.refreshes, 0);
  });

  test('un tema prohibido no renueva: vuelve a preguntar el acceso', () async {
    server.forbidden.add('/topic/fleet');
    await logIn();
    live.start();
    await until(() => backend.asked >= 3);
    expect(backend.refreshes, 0);
  });

  test('una cuenta desactivada termina sin sesión', () async {
    await logIn();
    live.start();
    await connected();
    server.accepts = (_) => false;
    backend.rejectRefresh = true;
    await server.drop(1008, 'acceso cambiado');
    await until(() => !session.isLoggedIn);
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
