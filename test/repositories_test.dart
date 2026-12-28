import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flotas_lite_app/core/live/live_client.dart';
import 'package:flotas_lite_app/features/alerts/data/alert_repository_impl.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert_repository.dart';
import 'package:flotas_lite_app/features/auth/data/auth_repository_impl.dart';
import 'package:flotas_lite_app/features/geofences/data/geofence_repository_impl.dart';
import 'package:flotas_lite_app/features/users/data/user_repository_impl.dart';
import 'package:flotas_lite_app/core/session/session_manager.dart';
import 'package:flotas_lite_app/features/vehicles/data/vehicle_repository_impl.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle_repository.dart';
import 'package:flotas_lite_app/core/network/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';

class MockLive extends Mock implements LiveClient {}

class MockSession extends Mock implements SessionManager {}

/// Responde con [respond] y guarda lo que recibió.
class FakeServer implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  late (int, Object?) Function(RequestOptions) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeServer server;
  late Dio dio;

  setUp(() {
    server = FakeServer();
    dio = Dio()..httpClientAdapter = server;
  });

  test('reconocer varias envía los ids en una sola petición', () async {
    server.respond = (_) => (
      200,
      [
        {
          'id': 7,
          'type': 'NO_SIGNAL',
          'vehicleId': 1,
          'message': 'SIM-001 sin señal hace 5 min',
          'createdAt': '2026-12-23T12:00:00Z',
          'acknowledgedAt': '2026-12-23T12:10:00Z',
        },
      ],
    );
    final alerts = await AlertRepositoryImpl(dio, MockLive()).acknowledgeAll([7, 8]);
    final request = server.requests.single;
    expect((request.method, request.path), ('POST', '/api/alerts/acknowledge'));
    expect(request.data, {
      'ids': [7, 8],
    });
    expect((alerts.single.id, alerts.single.isOpen), (7, false));
  });

  test('generar una clave la pide al servidor y la devuelve', () async {
    server.respond = (_) => (
      200,
      {
        'vehicle': {
          'id': 4,
          'plate': 'AAAA11',
          'name': 'Camión',
          'speedLimitKmh': 80.0,
          'active': false,
          'lastPosition': null,
        },
        'deviceKey': 'clave-nueva',
      },
    );
    final result = await VehicleRepositoryImpl(dio, MockLive()).regenerateKey(4);
    final request = server.requests.single;
    expect((request.method, request.path), ('POST', '/api/vehicles/4/device-key'));
    expect((result.vehicle.id, result.vehicle.active, result.deviceKey), (4, false, 'clave-nueva'));
  });

  test('los viajes se piden en UTC, con la Z', () async {
    server.respond = (_) => (200, {'distanceKm': 0, 'trips': <Object>[], 'stops': <Object>[]});
    final from = DateTime(2026, 12, 23);
    await VehicleRepositoryImpl(
      dio,
      MockLive(),
    ).trips(4, from: from, to: from.add(const Duration(hours: 1)));
    final request = server.requests.single;
    expect(request.path, '/api/vehicles/4/trips');
    final sent = request.queryParameters['from'] as String;
    expect(sent, endsWith('Z'));
    expect(DateTime.parse(sent).isAtSameMomentAs(from), isTrue);
    expect(request.queryParameters['to'], endsWith('Z'));
  });

  test('cambiar la clave propia cierra la sesión solo si el servidor la cambió', () async {
    final session = MockSession();
    when(session.logout).thenAnswer((_) async {});
    final auth = AuthRepositoryImpl(session, dio);
    server.respond = (_) => (
      400,
      {
        'errors': {'currentPassword': 'no es tu clave actual'},
      },
    );
    await expectLater(
      auth.changePassword(current: 'otra', next: ' clave nueva larga '),
      throwsA(
        isA<ApiException>().having((e) => e.fieldErrors, 'campos', {
          'currentPassword': 'no es tu clave actual',
        }),
      ),
    );
    verifyNever(session.logout);

    server.respond = (_) => (204, null);
    await auth.changePassword(current: 'actual', next: ' clave nueva larga ');
    final request = server.requests.last;
    expect((request.method, request.path), ('PUT', '/api/auth/password'));
    // Los espacios son parte de la clave.
    expect(request.data, {'currentPassword': 'actual', 'newPassword': ' clave nueva larga '});
    verify(session.logout).called(1);
  });

  group('alertas', () {
    const json = {
      'id': 7,
      'type': 'OVERSPEED',
      'vehicleId': 1,
      'message': 'SIM-001 a 95 km/h',
      'createdAt': '2026-12-23T12:00:00Z',
      'acknowledgedAt': null,
    };

    test('las pendientes se piden hasta el máximo; todas, de a 100', () async {
      server.respond = (_) => (200, [json]);
      final alerts = AlertRepositoryImpl(dio, MockLive());
      expect((await alerts.list(onlyOpen: true)).single.id, 7);
      expect(server.requests.last.path, '/api/alerts');
      expect(server.requests.last.queryParameters, {'open': true, 'limit': maxOpenAlerts});
      await alerts.list(onlyOpen: false);
      expect(server.requests.last.queryParameters, {'open': false, 'limit': 100});
    });

    test('reconocer una devuelve la alerta ya reconocida', () async {
      server.respond = (_) => (200, {...json, 'acknowledgedAt': '2026-12-23T12:10:00Z'});
      final alert = await AlertRepositoryImpl(dio, MockLive()).acknowledge(7);
      final request = server.requests.single;
      expect((request.method, request.path), ('POST', '/api/alerts/7/acknowledge'));
      expect(alert.isOpen, isFalse);
    });

    test('las que llegan en vivo se traducen igual', () async {
      final live = MockLive();
      when(() => live.alerts).thenAnswer((_) => Stream.value(json));
      when(() => live.onConnected).thenAnswer((_) => Stream.value(null));
      final alerts = AlertRepositoryImpl(dio, live);
      expect((await alerts.liveAlerts.single).message, 'SIM-001 a 95 km/h');
      await expectLater(alerts.onReconnected, emits(anything));
    });
  });

  group('vehículos', () {
    const position = {
      'lat': -33.4,
      'lng': -70.6,
      'speedKmh': 50,
      'heading': 90,
      'recordedAt': '2026-12-23T12:00:00Z',
    };
    const json = {
      'id': 4,
      'plate': 'AAAA11',
      'name': 'Camión',
      'speedLimitKmh': 80,
      'active': true,
      'lastPosition': position,
    };

    test('se listan, se crean, se editan y se desactivan con los campos de la API', () async {
      final vehicles = VehicleRepositoryImpl(dio, MockLive());
      server.respond = (_) => (200, [json]);
      final vehicle = (await vehicles.list()).single;
      expect(server.requests.last.path, '/api/vehicles');
      expect(vehicle.lastPosition!.point, const LatLng(-33.4, -70.6));

      server.respond = (_) => (201, {'vehicle': json, 'deviceKey': 'clave'});
      final created = await vehicles.create(plate: 'AAAA11', name: 'Camión', speedLimitKmh: 80);
      expect((server.requests.last.method, server.requests.last.path), ('POST', '/api/vehicles'));
      expect(server.requests.last.data, {'plate': 'AAAA11', 'name': 'Camión', 'speedLimitKmh': 80});
      expect((created.vehicle, created.deviceKey), (vehicle, 'clave'));

      server.respond = (_) => (200, {...json, 'name': 'Furgón'});
      final updated = await vehicles.update(vehicle.copyWith(name: 'Furgón'));
      expect((server.requests.last.method, server.requests.last.path), ('PUT', '/api/vehicles/4'));
      expect(server.requests.last.data, {
        'plate': 'AAAA11',
        'name': 'Furgón',
        'speedLimitKmh': 80,
        'active': true,
      });
      expect(updated.name, 'Furgón');

      server.respond = (_) => (204, null);
      await vehicles.deactivate(4);
      expect(
        (server.requests.last.method, server.requests.last.path),
        ('DELETE', '/api/vehicles/4'),
      );
    });

    test('el historial se pide con su límite', () async {
      server.respond = (_) => (200, [position]);
      final history = await VehicleRepositoryImpl(dio, MockLive()).history(4);
      expect(server.requests.single.path, '/api/vehicles/4/positions');
      expect(server.requests.single.queryParameters, {'limit': historyLimit});
      expect((history.single.speedKmh, history.single.heading), (50, 90));
    });

    test('las posiciones en vivo dicen de qué vehículo son', () async {
      final live = MockLive();
      when(() => live.positions).thenAnswer((_) => Stream.value({...position, 'vehicleId': 4}));
      when(() => live.onConnected).thenAnswer((_) => Stream.value(null));
      final vehicles = VehicleRepositoryImpl(dio, live);
      final moved = await vehicles.livePositions.single;
      expect((moved.vehicleId, moved.position.point), (4, const LatLng(-33.4, -70.6)));
      await expectLater(vehicles.onReconnected, emits(anything));
    });
  });

  test('las geocercas viajan como GeoJSON: longitud primero y el anillo cerrado', () async {
    const ring = [
      [-70.6, -33.4],
      [-70.5, -33.4],
      [-70.5, -33.5],
      [-70.6, -33.4],
    ];
    const area = {
      'type': 'Polygon',
      'coordinates': [ring],
    };
    const json = {
      'id': 3,
      'name': 'Bodega',
      'area': area,
      'alertOnEnter': true,
      'alertOnExit': false,
      'active': true,
    };
    final live = MockLive();
    when(() => live.onConnected).thenAnswer((_) => Stream.value(null));
    final geofences = GeofenceRepositoryImpl(dio, live);

    server.respond = (_) => (200, [json]);
    final geofence = (await geofences.list()).single;
    expect(geofence.boundary, const [
      LatLng(-33.4, -70.6),
      LatLng(-33.4, -70.5),
      LatLng(-33.5, -70.5),
    ]);

    server.respond = (_) => (200, json);
    final created = await geofences.create(
      name: 'Bodega',
      boundary: geofence.boundary,
      alertOnEnter: true,
      alertOnExit: false,
    );
    expect(created, geofence);
    expect((server.requests.last.method, server.requests.last.path), ('POST', '/api/geofences'));
    expect(server.requests.last.data, {
      'name': 'Bodega',
      'area': area,
      'alertOnEnter': true,
      'alertOnExit': false,
    });

    await geofences.update(geofence);
    expect((server.requests.last.method, server.requests.last.path), ('PUT', '/api/geofences/3'));
    expect((server.requests.last.data as Map)['active'], isTrue);

    server.respond = (_) => (204, null);
    await geofences.deactivate(3);
    expect(
      (server.requests.last.method, server.requests.last.path),
      ('DELETE', '/api/geofences/3'),
    );
    await expectLater(geofences.onReconnected, emits(anything));
  });

  test('iniciar sesión traduce el error y cerrarla se delega', () async {
    final session = MockSession();
    when(session.logout).thenAnswer((_) async {});
    when(() => session.login('ana@ejemplo.cl', 'mala')).thenThrow(
      DioException.badResponse(
        statusCode: 401,
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 401,
          data: {'detail': 'Correo o contraseña incorrectos'},
        ),
      ),
    );
    final auth = AuthRepositoryImpl(session, dio);
    await expectLater(
      auth.login('ana@ejemplo.cl', 'mala'),
      throwsA(
        isA<ApiException>().having((e) => '$e', 'mensaje', 'Correo o contraseña incorrectos'),
      ),
    );
    await auth.logout();
    verify(session.logout).called(1);
  });

  test('una respuesta que no es el JSON esperado se explica', () async {
    server.respond = (_) => (200, [1]);
    await expectLater(
      VehicleRepositoryImpl(dio, MockLive()).list(),
      throwsA(isA<ApiException>().having((e) => e.message, 'mensaje', contains('inesperada'))),
    );
  });

  group('usuarios', () {
    const ana = {
      'id': 5,
      'email': 'ana@ejemplo.cl',
      'name': 'Ana',
      'role': 'DRIVER',
      'vehicleId': 3,
      'active': true,
    };
    late UserRepositoryImpl users;
    setUp(() => users = UserRepositoryImpl(dio));

    test('se listan, se crean y se editan con los campos de la API', () async {
      server.respond = (_) => (
        200,
        [
          ana,
          {...ana, 'id': 1, 'role': 'ADMIN', 'vehicleId': null},
        ],
      );
      final list = await users.list();
      expect(
        [for (final u in list) (u.id, u.isAdmin, u.vehicleId)],
        [(5, false, 3), (1, true, null)],
      );

      server.respond = (_) => (200, ana);
      await users.create(
        email: 'ana@ejemplo.cl',
        name: 'Ana',
        password: 'una clave larga',
        isAdmin: false,
        vehicleId: 3,
      );
      expect((server.requests.last.method, server.requests.last.path), ('POST', '/api/users'));
      expect(server.requests.last.data, {
        'email': 'ana@ejemplo.cl',
        'name': 'Ana',
        'password': 'una clave larga',
        'role': 'DRIVER',
        'vehicleId': 3,
      });

      await users.update(list.last);
      expect((server.requests.last.method, server.requests.last.path), ('PUT', '/api/users/1'));
      expect(server.requests.last.data, {
        'name': 'Ana',
        'role': 'ADMIN',
        'vehicleId': null,
        'active': true,
      });
    });

    test('restablecer la clave propia explica dónde cambiarla', () async {
      server.respond = (_) => (204, null);
      await users.resetPassword(5, 'una clave larga');
      final request = server.requests.single;
      expect((request.method, request.path), ('PUT', '/api/users/5/password'));
      expect(request.data, {'password': 'una clave larga'});

      server.respond = (_) => (409, {'detail': 'PUT /api/auth/password'});
      await expectLater(
        users.resetPassword(1, 'una clave larga'),
        throwsA(isA<ApiException>().having((e) => e.message, 'mensaje', contains('menú Cuenta'))),
      );
    });

    test('un correo repetido muestra el mensaje del servidor', () async {
      server.respond = (_) =>
          (409, {'detail': 'Ya existe un usuario con el correo ana@ejemplo.cl'});
      await expectLater(
        users.create(email: '', name: '', password: '', isAdmin: true, vehicleId: null),
        throwsA(isA<ApiException>().having((e) => e.message, 'mensaje', startsWith('Ya existe'))),
      );
    });
  });

  group('recorrido', () {
    // Una posición cada 2 s, de la más antigua (id 1) a la más nueva. Cada par comparte la hora.
    String timeOf(int id) =>
        DateTime.utc(2026, 12, 23, 12).add(Duration(seconds: id ~/ 2 * 2)).toIso8601String();

    /// Pagina como el backend: de la más nueva a la más antigua, con el cursor (hora, id).
    void serve(int total, {int? failAt}) => server.respond = (options) {
      if (server.requests.length == failAt) return (500, {'detail': 'técnico'});
      final query = options.queryParameters;
      final (before, beforeId) = (query['before'] as String?, query['beforeId'] as int?);
      return (
        200,
        [
          for (var id = total; id > 0; id--)
            if (before == null ||
                timeOf(id).compareTo(before) < 0 ||
                (timeOf(id) == before && id < beforeId!))
              {
                'id': id,
                'lat': id / 1000,
                'lng': -70.6,
                'speedKmh': 50,
                'heading': 90,
                'recordedAt': timeOf(id),
              },
        ].take(query['limit'] as int).toList(),
      );
    };

    Future<List<int>> load() async {
      final points = await VehicleRepositoryImpl(
        dio,
        MockLive(),
      ).route(4, from: DateTime.utc(2026, 12, 23, 12), to: DateTime.utc(2026, 12, 23, 20));
      return [for (final p in points) (p.point.latitude * 1000).round()];
    }

    List<int> newest(int total, [int count = 5000]) => [
      for (var id = total; id > 0 && id > total - count; id--) id,
    ];

    test('una página basta si trae menos de 500', () async {
      serve(120);
      expect(await load(), newest(120));
      final query = server.requests.single.queryParameters;
      expect(query['from'], '2026-12-23T12:00:00.000Z');
      expect(query['to'], '2026-12-23T20:00:00.000Z');
      expect(query.containsKey('before'), isFalse);
    });

    test('junta las páginas sin repetir ni saltar, aunque compartan la hora', () async {
      serve(1260);
      // El corte entre las dos primeras páginas separa dos posiciones de la misma hora.
      expect(timeOf(761), timeOf(760));
      expect(await load(), newest(1260));
      expect(server.requests, hasLength(3));
      expect(server.requests[1].queryParameters['beforeId'], 761);
    });

    test('un viaje de exactamente 5.000 llega entero', () async {
      serve(5000);
      expect(await load(), newest(5000));
      expect(server.requests, hasLength(10));
    });

    test('se detiene en 5.000, las más recientes', () async {
      serve(6000);
      expect(await load(), newest(6000));
      expect(server.requests, hasLength(10));
    });

    test('si falla una página, falla todo', () async {
      serve(1260, failAt: 2);
      await expectLater(
        load(),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 500)),
      );
      expect(server.requests, hasLength(2));
    });
  });
}
