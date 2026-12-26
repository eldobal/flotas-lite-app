import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flotas_lite_app/core/network/auth_interceptor.dart';
import 'package:flotas_lite_app/core/session/access.dart';
import 'package:flotas_lite_app/core/session/session_manager.dart';
import 'package:flotas_lite_app/core/session/token_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

  /// Lo que responde el servidor sobre el rol y el vehículo.
  Map<String, Object?> user = {'role': 'ADMIN', 'vehicleId': null};
  int asked = 0;

  /// El estado de cada respuesta de /me, en orden. Sin red es 0; al acabarse, 200.
  final meStatus = <int>[];
  Completer<void>? holdMe;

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
    if (options.path == '/api/auth/login') {
      return _json(200, {
        'accessToken': 'access-$generation',
        'refreshToken': 'refresh-$generation',
        'expiresInSeconds': 3600,
        ...user,
      });
    }
    if (options.path == '/api/auth/me') {
      asked++;
      final answer = user;
      final status = meStatus.isEmpty ? 200 : meStatus.removeAt(0);
      await holdMe?.future;
      if (status == 0) {
        throw DioException.connectionError(requestOptions: options, reason: 'sin red');
      }
      if (status != 200) return _json(status, {'detail': 'no'});
      return options.headers['Authorization'] == 'Bearer access-$generation'
          ? _json(200, answer)
          : _json(401, {'detail': 'no'});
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
        ...user,
      });
    }
    if (options.path == '/api/geofences') return _json(403, {'detail': 'No tienes permiso'});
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

  test('un 403 no renueva', () async {
    await session.refresh();
    await expectLater(api.get<void>('/api/geofences'), throwsA(isA<DioException>()));
    expect(backend.refreshes, 1);
  });

  group('rol y vehículo', () {
    const driver = {'role': 'DRIVER', 'vehicleId': 7};
    late int notified;

    setUp(() {
      notified = 0;
      session.addListener(() => notified++);
    });

    test('llegan con el login y con la renovación, y se guardan', () async {
      await session.logout();
      backend.user = driver;
      await session.login('ana@flotas.dev', 'clave');
      expect(session.access, const Access.driver(7));
      expect(storage.saved!.user, const Access.driver(7));

      notified = 0;
      await session.refresh();
      expect(notified, 0);
      backend.user = {'role': 'DRIVER', 'vehicleId': 9};
      await session.refresh();
      expect(session.access, const Access.driver(9));
      expect(notified, 1);
    });

    test('un rol desconocido tiene los permisos de un conductor', () {
      expect(Access.fromJson(const {'role': 'SUPERVISOR'}), const Access.driver(null));
    });

    test('se recuperan al abrir la app; sin rol guardado es administrador', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      const old = '{"access":"a","refresh":"r","expiresAt":"2026-12-24T10:00:00.000"}';
      FlutterSecureStorage.setMockInitialValues({'session': old});
      const real = TokenStorage();
      final read = (await real.read())!;
      expect(read.user, const Access.admin());
      await real.write(read.withUser(const Access.driver(7)));
      expect((await real.read())!.user, const Access.driver(7));
      await real.write(read.withUser(const Access.driver(null)));
      expect((await real.read())!.user, const Access.driver(null));
    });

    test('syncAccess avisa solo si cambió', () async {
      await session.refresh();
      await session.syncAccess();
      expect(notified, 0);
      backend.user = driver;
      await session.syncAccess();
      expect(session.access, const Access.driver(7));
      expect(storage.saved!.user, const Access.driver(7));
      expect(notified, 1);
    });

    test('syncAccess con el token rechazado renueva una sola vez', () async {
      backend.user = driver;
      await session.syncAccess();
      expect(session.access, const Access.driver(7));
      expect(backend.refreshes, 1);
    });

    test('syncAccess falla ante un error del servidor, sin renovar', () async {
      await session.refresh();
      backend.meStatus.add(500);
      await expectLater(session.syncAccess(), throwsA(isA<DioException>()));
      expect(backend.refreshes, 1);
      expect(session.isLoggedIn, isTrue);
    });

    test('una renovación durante syncAccess conserva los tokens nuevos', () async {
      await session.refresh();
      backend
        ..holdMe = Completer()
        ..user = driver;
      final syncing = session.syncAccess();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      // La renovación no trae el cambio: solo lo sabe la respuesta pendiente.
      backend.user = {'role': 'ADMIN', 'vehicleId': null};
      await session.refresh();
      // El servidor ya había aceptado el token anterior.
      backend.generation = 2;
      backend.holdMe!.complete();
      await syncing;
      expect(storage.saved!.refresh, 'refresh-3');
      expect(session.access, const Access.driver(7));
    });

    test('un cambio de acceso durante una renovación no descarta su resultado', () async {
      await session.refresh();
      for (final rejected in [false, true]) {
        backend
          ..user = {'role': 'DRIVER', 'vehicleId': rejected ? 9 : 7}
          ..rejectRefresh = rejected
          ..holdRefresh = Completer();
        final refreshing = session.refresh().then((_) => true, onError: (_) => false);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        // El token anterior sigue vigente mientras viaja la renovación.
        await session.syncAccess();
        backend.holdRefresh!.complete();
        expect(await refreshing, !rejected);
        expect(storage.saved?.refresh, rejected ? isNull : 'refresh-3');
        expect(session.isLoggedIn, !rejected);
      }
    });

    test('cerrar sesión o entrar con otra cuenta descarta la respuesta pendiente', () async {
      await session.refresh();
      for (final again in [false, true]) {
        if (!session.isLoggedIn) await session.login('demo@flotas.dev', 'clave');
        backend
          ..holdMe = Completer()
          ..user = driver;
        final syncing = expectLater(session.syncAccess(), throwsStateError);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await session.logout();
        backend.user = {'role': 'ADMIN', 'vehicleId': null};
        if (again) await session.login('demo@flotas.dev', 'clave');
        backend.holdMe!.complete();
        await syncing;
        expect(session.access, again ? const Access.admin() : isNull);
      }
    });
  });
}
