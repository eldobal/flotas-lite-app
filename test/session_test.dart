import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flotas_lite_app/core/network/auth_interceptor.dart';
import 'package:flotas_lite_app/core/session/session_manager.dart';
import 'package:flotas_lite_app/core/session/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStorage implements TokenStorage {
  SessionTokens? saved;
  bool failing = false;

  @override
  Future<SessionTokens?> read() async => saved;
  @override
  Future<void> write(SessionTokens t) async => failing ? throw Exception('bloqueado') : saved = t;
  @override
  Future<void> clear() async => failing ? throw Exception('bloqueado') : saved = null;
}

/// Imita al backend: cada refresh token sirve una vez y solo vale el último access token.
class FakeBackend implements HttpClientAdapter {
  int refreshes = 0;
  int logouts = 0;
  int generation = 1;
  bool offlineOnRefresh = false;
  bool rejectRefresh = false;
  bool rejectAlways = false;
  Completer<void>? holdRefresh;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    if (options.path == '/api/auth/logout') {
      logouts++;
      return _json(204, null);
    }
    if (options.path == '/api/auth/refresh') {
      refreshes++;
      await holdRefresh?.future;
      if (offlineOnRefresh) {
        throw DioException.connectionError(requestOptions: options, reason: 'sin red');
      }
      final sent = (options.data as Map)['refreshToken'];
      if (rejectRefresh || sent != 'refresh-$generation') return _json(401, {'detail': 'no'});
      generation++;
      return _json(200, {
        'accessToken': 'access-$generation',
        'refreshToken': 'refresh-$generation',
        'expiresInSeconds': 3600,
      });
    }
    final valid = options.headers['Authorization'] == 'Bearer access-$generation';
    return valid && !rejectAlways ? _json(200, {'ok': true}) : _json(401, {'detail': 'no'});
  }

  ResponseBody _json(int status, Object? body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeBackend backend;
  late MemoryStorage storage;
  late SessionManager session;
  late Dio api;

  setUp(() async {
    backend = FakeBackend();
    storage = MemoryStorage()
      ..saved = SessionTokens(
        access: 'vencido',
        refresh: 'refresh-1',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );
    final plain = Dio()..httpClientAdapter = backend;
    session = SessionManager(plain, storage);
    await session.restore();
    api = Dio()
      ..httpClientAdapter = backend
      ..interceptors.add(AuthInterceptor(session, plain));
  });

  test('varios 401 a la vez producen una sola renovación y todos se reintentan', () async {
    final responses = await Future.wait([
      for (var i = 0; i < 5; i++) api.get<Map<String, dynamic>>('/api/vehicles'),
      // La conexión en vivo renueva por la misma vía.
      session.refresh().then((_) => api.get<Map<String, dynamic>>('/api/alerts')),
    ]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(backend.refreshes, 1);
    expect(storage.saved!.refresh, 'refresh-2');
  });

  test('sin red al renovar, la sesión se conserva y se puede reintentar', () async {
    backend.offlineOnRefresh = true;
    await expectLater(api.get<void>('/api/vehicles'), throwsA(isA<DioException>()));
    expect(session.isLoggedIn, isTrue);
    expect(storage.saved, isNotNull);

    backend.offlineOnRefresh = false;
    expect((await api.get<dynamic>('/api/vehicles')).statusCode, 200);
  });

  test('un 401 al renovar cierra la sesión y avisa', () async {
    backend.rejectRefresh = true;
    var notified = 0;
    session.addListener(() => notified++);

    await expectLater(api.get<void>('/api/vehicles'), throwsA(isA<DioException>()));
    expect(session.isLoggedIn, isFalse);
    expect(storage.saved, isNull);
    expect(notified, 1);
  });

  test('un 401 también en el reintento no entra en bucle', () async {
    backend.rejectAlways = true;
    await expectLater(api.get<void>('/api/vehicles'), throwsA(isA<DioException>()));
    expect(backend.refreshes, 1);
    expect(session.isLoggedIn, isTrue);
  });

  test('cerrar sesión durante una renovación no la revive', () async {
    backend.holdRefresh = Completer();
    final refreshing = session.refresh();
    await session.logout();
    backend.holdRefresh!.complete();
    await refreshing;

    expect(session.isLoggedIn, isFalse);
    expect(storage.saved, isNull);
  });

  test('si el teléfono no puede guardar, la sesión sigue y se cierra en el servidor', () async {
    storage.failing = true;
    expect((await api.get<dynamic>('/api/vehicles')).statusCode, 200);
    expect(session.accessToken, 'access-2');

    await session.logout();
    expect(session.isLoggedIn, isFalse);
    expect(backend.logouts, 1);
  });

  test('freshToken renueva solo si el token está por vencer', () async {
    expect(await session.freshToken(), 'vencido');
    storage.saved = SessionTokens(
      access: 'vencido',
      refresh: 'refresh-1',
      expiresAt: DateTime.now().add(const Duration(seconds: 30)),
    );
    await session.restore();
    expect(await session.freshToken(), 'access-2');
  });
}
