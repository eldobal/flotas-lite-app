import 'dart:async';

import 'package:flotas_lite_app/core/network/api_exception.dart';
import 'package:flotas_lite_app/core/submit_cubit.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert.dart';
import 'package:flotas_lite_app/features/alerts/presentation/alerts_cubit.dart';
import 'package:flotas_lite_app/features/geofences/domain/geofence.dart';
import 'package:flotas_lite_app/features/geofences/presentation/geofence_creation.dart';
import 'package:flotas_lite_app/features/geofences/presentation/geofences_cubit.dart';
import 'package:flotas_lite_app/features/vehicles/domain/trip.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle.dart';
import 'package:flotas_lite_app/features/vehicles/presentation/fleet_cubit.dart';
import 'package:flotas_lite_app/features/vehicles/presentation/history_cubit.dart';
import 'package:flotas_lite_app/features/vehicles/presentation/route_cubit.dart';
import 'package:flotas_lite_app/features/vehicles/presentation/trips_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'fakes.dart';

const _failure = ApiException('falló');

const _geofence = Geofence(
  id: 1,
  name: 'Bodega',
  boundary: [LatLng(0, 0), LatLng(0, 1), LatLng(1, 1)],
  alertOnEnter: true,
  alertOnExit: true,
  active: true,
);

void main() {
  group('FleetCubit', () {
    late FakeVehicles repository;
    late FleetCubit cubit;

    setUp(() {
      repository = FakeVehicles();
      cubit = FleetCubit(repository);
    });
    tearDown(() => cubit.close());

    test('una posición nueva mueve el vehículo y una antigua se ignora', () async {
      repository.onList = () async => [vehicle(1, 'AAAA11', position: positionAt(5))];
      await cubit.load();

      repository.live.add((vehicleId: 1, position: positionAt(4, lat: -30)));
      expect(cubit.state.items.single.lastPosition, positionAt(5));

      repository.live.add((vehicleId: 1, position: positionAt(6, lat: -31)));
      expect(cubit.state.items.single.lastPosition, positionAt(6, lat: -31));
    });

    test('una carga lenta no pisa la posición que llegó en vivo mientras tanto', () async {
      repository.onList = () async => [vehicle(1, 'AAAA11', position: positionAt(1))];
      await cubit.load();

      final slow = Completer<List<Vehicle>>();
      repository.onList = () => slow.future;
      final loading = cubit.load();
      repository.live.add((vehicleId: 1, position: positionAt(9)));
      slow.complete([vehicle(1, 'AAAA11', position: positionAt(2))]);
      await loading;

      expect(cubit.state.items.single.lastPosition, positionAt(9));
    });

    test('si la recarga falla, conserva lo que había y muestra el error', () async {
      repository.onList = () async => [vehicle(1, 'AAAA11')];
      await cubit.load();
      repository.onList = () async => throw _failure;
      await cubit.load();

      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.error, 'falló');
      expect(cubit.state.loading, isFalse);
    });

    test('recarga al reconectar', () async {
      await cubit.load();
      repository.onList = () async => [vehicle(1, 'AAAA11')];
      repository.reconnected.add(null);
      await pumpEventQueue();
      expect(cubit.state.items, hasLength(1));
    });

    test('crear agrega el vehículo en orden y devuelve la clave; desactivar lo marca', () async {
      repository.onList = () async => [vehicle(1, 'AAAA11'), vehicle(2, 'ZZZZ99')];
      await cubit.load();

      final key = await cubit.create(plate: 'mmmm55', name: 'Nuevo', speedLimitKmh: 60);
      expect(key, 'clave-gps');
      expect(cubit.state.items.map((v) => v.plate), ['AAAA11', 'MMMM55', 'ZZZZ99']);

      await cubit.setActive(cubit.state.items.first, active: false);
      expect(cubit.state.items.first.active, isFalse);
    });
  });

  test('reactivar un vehículo conserva lo que otra persona cambió', () async {
    final old = vehicle(1, 'AAAA11').copyWith(active: false);
    final repository = FakeVehicles()..onList = () async => [old];
    final cubit = FleetCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();

    repository.onList = () async => throw noConnection;
    await expectLater(cubit.setActive(old, active: true), throwsA(noConnection));
    expect(cubit.state.items, [old]);

    repository.onList = () async => [old.copyWith(speedLimitKmh: 50)];
    await cubit.setActive(old, active: true);
    expect(cubit.state.items, [old.copyWith(speedLimitKmh: 50, active: true)]);
  });

  test('generar una clave la devuelve sin guardarla y conserva la última posición', () async {
    final repository = FakeVehicles()
      ..onList = () async => [vehicle(1, 'AAAA11', position: positionAt(1))];
    final cubit = FleetCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    expect(await cubit.regenerateKey(1), 'clave-nueva');
    expect(cubit.state.items.single.lastPosition, positionAt(1));
    expect('${cubit.state.props}', isNot(contains('clave-nueva')));
  });

  group('HistoryCubit', () {
    late FakeVehicles repository;
    late HistoryCubit cubit;

    setUp(() {
      repository = FakeVehicles();
      cubit = HistoryCubit(repository, 1);
    });
    tearDown(() => cubit.close());

    test('cada posición en vivo de ese vehículo alarga el recorrido', () async {
      repository.onHistory = () async => [positionAt(2), positionAt(1)];
      await cubit.load();
      repository.live
        ..add((vehicleId: 1, position: positionAt(3)))
        ..add((vehicleId: 2, position: positionAt(4)))
        ..add((vehicleId: 1, position: positionAt(5)))
        // Atrasada y repetida: no cuentan.
        ..add((vehicleId: 1, position: positionAt(4)))
        ..add((vehicleId: 1, position: positionAt(5)));
      expect(cubit.state.items, [
        for (final m in [5, 3, 2, 1]) positionAt(m),
      ]);
    });

    test('conserva las 500 más recientes', () async {
      List<VehiclePosition> last(int count, {required int until}) => [
        for (var m = until; m > until - count; m--) positionAt(m),
      ];
      repository.onHistory = () async => last(500, until: 500);
      await cubit.load();
      for (var m = 501; m <= 522; m++) {
        repository.live.add((vehicleId: 1, position: positionAt(m)));
      }
      expect(cubit.state.items, last(500, until: 522));

      // También las que esperaron a que terminara una carga.
      final slow = Completer<List<VehiclePosition>>();
      repository.onHistory = () => slow.future;
      final loading = cubit.load();
      repository.live.add((vehicleId: 1, position: positionAt(523)));
      slow.complete(last(500, until: 522));
      await loading;
      expect(cubit.state.items, last(500, until: 523));

      repository.onHistory = () async => last(30, until: 600);
      await cubit.load();
      repository.live
        ..add((vehicleId: 1, position: positionAt(601)))
        ..add((vehicleId: 1, position: positionAt(602)));
      expect(cubit.state.items, last(32, until: 602));
    });

    test('lo que llega durante la primera carga espera y no se repite', () async {
      final slow = Completer<List<VehiclePosition>>();
      repository.onHistory = () => slow.future;
      final loading = cubit.load();
      repository.live
        ..add((vehicleId: 1, position: positionAt(2)))
        ..add((vehicleId: 1, position: positionAt(3)));
      expect(cubit.state.items, isEmpty);
      slow.complete([positionAt(2), positionAt(1)]);
      await loading;
      expect(cubit.state.items, [
        for (final m in [3, 2, 1]) positionAt(m),
      ]);
    });
  });

  group('AlertsCubit', () {
    late FakeAlerts repository;
    late AlertsCubit cubit;

    setUp(() {
      repository = FakeAlerts();
      cubit = AlertsCubit(repository);
    });
    tearDown(() => cubit.close());

    List<int> open() => [
      for (final a in cubit.state.items)
        if (a.isOpen) a.id,
    ];

    test('une pendientes y recientes sin repetir, de la más nueva a la más antigua', () async {
      repository.onList = (onlyOpen) async =>
          onlyOpen ? [alert(3), alert(1)] : [alert(3), alert(2, open: false)];
      await cubit.load();
      expect(cubit.state.items.map((a) => a.id), [3, 2, 1]);
      expect(open(), [3, 1]);
    });

    test('una alerta en vivo durante la carga no se pierde', () async {
      final slow = Completer<List<Alert>>();
      repository.onList = (_) => slow.future;
      final loading = cubit.load();
      repository.live.add(alert(7));
      slow.complete([alert(1)]);
      await loading;
      expect(open(), [7, 1]);
    });

    test('una alerta en vivo atrasada queda en su lugar y una repetida no se duplica', () async {
      repository.onList = (_) async => [alert(5), alert(2, open: false)];
      await cubit.load();
      for (final id in [3, 7, 5, 2, 7]) {
        repository.live.add(alert(id));
      }
      expect(cubit.state.items.map((a) => a.id), [7, 5, 3, 2]);
      expect(open(), [7, 5, 3]); // La 2 sigue reconocida.
    });

    test(
      'un reconocimiento ajeno la saca de pendientes, y ninguna copia vieja la devuelve',
      () async {
        repository.onList = (_) async => [alert(2), alert(1)];
        await cubit.load();
        repository.live.add(alert(2, open: false));
        expect(open(), [1]);
        repository.live.add(alert(2));
        expect(open(), [1]);

        // La respuesta salió del servidor antes del reconocimiento.
        final slow = Completer<List<Alert>>();
        repository.onList = (_) => slow.future;
        final loading = cubit.load();
        repository.live.add(alert(1, open: false));
        slow.complete([alert(2, open: false), alert(1)]);
        await loading;
        expect(open(), isEmpty);
        expect(cubit.state.items, hasLength(2));
      },
    );

    test('si la reconocen entre las dos consultas de una carga, queda reconocida', () async {
      for (final acknowledgedInOpen in [true, false]) {
        repository.onList = (onlyOpen) async => [alert(1, open: onlyOpen != acknowledgedInOpen)];
        await cubit.load();
        expect(open(), isEmpty, reason: '$acknowledgedInOpen');
      }
    });

    test('reconocer la saca de pendientes; si falla, sigue ahí', () async {
      repository.onList = (_) async => [alert(1)];
      await cubit.load();

      repository.failure = _failure;
      await expectLater(cubit.acknowledge(1), throwsA(_failure));
      expect(open(), [1]);

      repository.failure = null;
      await cubit.acknowledge(1);
      expect(open(), isEmpty);
      expect(cubit.state.items, hasLength(1));
    });

    test('avisa que puede haber más solo según la última carga', () async {
      List<Alert> last(int count) => [for (var id = count; id > 0; id--) alert(id)];
      Future<void> loadOpen(int count) {
        repository.onList = (onlyOpen) async => onlyOpen ? last(count) : const [];
        return cubit.load();
      }

      await loadOpen(499);
      repository.live
        ..add(alert(900))
        ..add(alert(901));
      expect((open().length, cubit.mayHaveMore), (501, false));

      await loadOpen(500);
      await cubit.acknowledge(1);
      expect((open().length, cubit.mayHaveMore), (499, true));
      repository.onList = (_) async => throw _failure;
      await cubit.load();
      expect(cubit.mayHaveMore, isTrue);

      await loadOpen(200);
      expect(cubit.mayHaveMore, isFalse);
    });

    test('se reconocen de una vez hasta 500, las más recientes', () async {
      repository.onList = (_) async => [for (var id = 500; id > 0; id--) alert(id)];
      await cubit.load();
      for (final id in [501, 502, 503]) {
        repository.live.add(alert(id));
      }
      expect(open(), hasLength(503));
      expect((cubit.openIds.length, cubit.openIds.first, cubit.openIds.last), (500, 503, 4));
    });

    test('reconocer varias deja pendiente la que llegó después y carga las siguientes', () async {
      repository.onList = (_) async => [alert(3), alert(2)];
      await cubit.load();
      final ids = cubit.openIds;
      repository.live.add(alert(4));
      repository.onList = (_) async => [alert(4), alert(1)];
      expect(await cubit.acknowledgeAll(ids), 2);
      expect(repository.acknowledged, [
        [3, 2],
      ]);
      expect(open(), [4]);
      await pumpEventQueue();
      expect(open(), [4, 1]);
    });

    test('si falla la recarga, las reconocidas siguen reconocidas', () async {
      repository.onList = (_) async => [alert(2), alert(1)];
      await cubit.load();
      repository.onList = (_) async => throw _failure;
      await cubit.acknowledgeAll([2, 1]);
      await pumpEventQueue();
      expect(open(), isEmpty);
      expect((cubit.state.items.length, cubit.state.error), (2, 'falló'));
    });

    test('un fallo de red muestra el error', () async {
      repository.onList = (_) async => throw _failure;
      await cubit.load();
      expect(cubit.state.error, 'falló');
    });
  });

  test('GeofencesCubit crea, desactiva y reactiva', () async {
    final cubit = GeofencesCubit(FakeGeofences());
    addTearDown(cubit.close);
    await cubit.load();
    await cubit.create(
      name: 'Bodega',
      boundary: const [LatLng(0, 0), LatLng(0, 1), LatLng(1, 1)],
      alertOnEnter: true,
      alertOnExit: false,
    );
    Geofence current() => cubit.state.items.single;
    expect(current().name, 'Bodega');
    await cubit.setActive(current(), active: false);
    expect(current().active, isFalse);
    await cubit.setActive(current(), active: true);
    expect(current().active, isTrue);
  });

  test('GeofencesCubit recarga al reconectar', () async {
    final repository = FakeGeofences();
    final cubit = GeofencesCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    repository.items = [_geofence];
    repository.reconnected.add(null);
    await pumpEventQueue();
    expect(cubit.state.items, [_geofence]);
  });

  test('reactivar conserva lo que otra persona cambió, y sin conexión no envía nada', () async {
    final old = _geofence.copyWith(active: false);
    final repository = FakeGeofences()..items = [old];
    final cubit = GeofencesCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    final changed = old.copyWith(
      boundary: const [LatLng(5, 5), LatLng(5, 6), LatLng(6, 6)],
      alertOnExit: false,
    );
    repository.items = [changed];

    repository.failure = noConnection;
    await expectLater(cubit.setActive(old, active: true), throwsA(noConnection));
    expect(repository.items, [changed]);
    expect(cubit.state.items, [old]);

    repository.failure = null;
    await cubit.setActive(old, active: true);
    expect(repository.items, [changed.copyWith(active: true)]);
    expect(cubit.state.items, repository.items);
  });

  group('GeofenceCreation', () {
    late FakeGeofences repository;
    late GeofencesCubit cubit;
    late GeofenceCreation creation;

    setUp(() {
      repository = FakeGeofences();
      cubit = GeofencesCubit(repository);
      creation = GeofenceCreation(cubit);
    });
    tearDown(() => cubit.close());

    Future<void> save(String name, {List<LatLng>? boundary}) => creation.save(
      name: name,
      boundary: boundary ?? _geofence.boundary,
      alertOnEnter: true,
      alertOnExit: true,
    );
    List<String> names() => [for (final g in repository.items) g.name];

    test('si el servidor la había guardado, el reintento la actualiza', () async {
      repository.loseResponse = true;
      await expectLater(save('Bodega'), throwsA(noConnection));
      // PostGIS puede redondear lo que devuelve.
      repository.items = [
        repository.items.single.copyWith(
          boundary: [
            for (final p in _geofence.boundary) LatLng(p.latitude + 1e-9, p.longitude - 1e-9),
          ],
        ),
      ];

      const moved = [LatLng(0, 0), LatLng(0, 2), LatLng(2, 2)];
      await save('Bodega norte', boundary: moved);
      expect(names(), ['Bodega norte']);
      expect(repository.items.single.boundary, moved);
      expect(cubit.state.items, repository.items);

      // Y si se vuelve a guardar, sigue siendo la misma.
      await save('Bodega sur');
      expect(names(), ['Bodega sur']);
    });

    test('si no la había guardado, el reintento la crea y no toca otra del mismo nombre', () async {
      final other = _geofence.copyWith(boundary: const [LatLng(8, 8), LatLng(8, 9), LatLng(9, 9)]);
      repository
        ..items = [other]
        ..failure = noConnection;
      await expectLater(save('Bodega'), throwsA(noConnection));
      await expectLater(save('Bodega'), throwsA(noConnection));
      expect(repository.items, [other]);

      repository.failure = null;
      await save('Bodega');
      expect(names(), ['Bodega', 'Bodega']);
      expect(repository.items.first, other);
    });

    test('un rechazo del servidor no obliga a revisar la lista', () async {
      repository.failure = const ApiException('Revisa', status: 400);
      await expectLater(save('Bodega'), throwsA(repository.failure));
      repository
        ..failure = null
        ..items = [_geofence]; // Igual a la rechazada, pero de otra persona.
      await save('Bodega');
      expect(repository.items, hasLength(2));
    });
  });

  // La respuesta de la carga que ya estaba en curso no trae el cambio.
  group('un cambio guardado durante una carga no se deshace', () {
    test('alerta reconocida', () async {
      var saved = [alert(1), alert(2)];
      final repository = FakeAlerts()..onList = (_) async => saved;
      final cubit = AlertsCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      final slow = Completer<List<Alert>>();
      repository.onList = (_) => slow.future;
      final loading = cubit.load();

      saved = [alert(1, open: false), alert(2)];
      repository.onList = (_) async => saved;
      await cubit.acknowledge(1);
      slow.complete([alert(1), alert(2)]);
      await loading;
      await pumpEventQueue();

      expect(cubit.openIds, [2]);
      expect(cubit.state.loading, isFalse);
    });

    test('vehículo editado, creado y desactivado', () async {
      final repository = FakeVehicles()
        ..onList = () async => [vehicle(1, 'AAAA11'), vehicle(2, 'BBBB22')];
      final cubit = FleetCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      final slow = Completer<List<Vehicle>>();

      for (final (change, expected) in [
        (() => cubit.save(vehicle(1, 'NUEVA1')), [vehicle(1, 'NUEVA1'), vehicle(2, 'BBBB22')]),
        (
          () => cubit.setActive(vehicle(2, 'BBBB22'), active: false),
          [vehicle(1, 'AAAA11'), vehicle(2, 'BBBB22').copyWith(active: false)],
        ),
        (
          () => cubit.create(plate: 'CCCC33', name: 'x', speedLimitKmh: 80),
          [vehicle(1, 'AAAA11'), vehicle(2, 'BBBB22'), vehicle(99, 'CCCC33')],
        ),
      ]) {
        repository.onList = () => slow.future;
        final loading = cubit.load();
        repository.onList = () async => expected;
        await change();
        if (!slow.isCompleted) slow.complete([vehicle(1, 'AAAA11'), vehicle(2, 'BBBB22')]);
        await loading;
        await pumpEventQueue();
        expect(cubit.state.items, unorderedEquals(expected));
      }
    });
  });

  test('SubmitCubit expone el error y permite limpiarlo', () async {
    final cubit = SubmitCubit();
    addTearDown(cubit.close);
    final states = <SubmitState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);

    expect(await cubit.run(() async => throw _failure), isFalse);
    cubit.clearError();
    expect(await cubit.run(() async {}), isTrue);
    await pumpEventQueue();
    expect(states, const [
      SubmitState(submitting: true),
      SubmitState(error: _failure),
      SubmitState(),
      SubmitState(submitting: true),
      SubmitState(),
    ]);
  });

  // Con TZ=America/Santiago pasa por los días de 23 y 25 horas.
  test('cada día va de su medianoche local hasta justo antes de la siguiente', () {
    const tick = Duration(microseconds: 1);
    for (var i = 0; i < 730; i++) {
      final day = DateTime(2026, 1, 1 + i);
      final (:from, :to) = dayRange(day);
      expect((from.day, to.day), (day.day, day.day), reason: '$day');
      expect(from.subtract(tick).day, isNot(day.day), reason: '$day');
      expect(to.add(tick), dayRange(DateTime(2026, 1, 2 + i)).from, reason: '$day');
    }
  });

  test('stepMinute avanza y retrocede 1 minuto sin pasarse de los extremos', () {
    VehiclePosition second(int s) => VehiclePosition(
      point: positionAt(0).point,
      recordedAt: positionAt(0).recordedAt.add(Duration(seconds: s)),
    );
    // Cada 10 segundos hasta el minuto 2; luego un hueco de 3 minutos y 30 segundos más.
    final positions = [for (var s = 0; s <= 120; s += 10) second(s), second(300), second(330)];
    int forward(int from) => stepMinute(positions, from, forward: true);
    int back(int from) => stepMinute(positions, from, forward: false);

    expect((forward(0), back(6)), (6, 0));
    expect((forward(12), back(13)), (13, 12)); // El hueco, en los dos sentidos.
    expect((forward(13), back(3)), (14, 0)); // Falta menos de un minuto para el extremo.
    expect((forward(14), back(0)), (14, 0));
  });

  test('RouteCubit avisa si falta el comienzo y no sigue las posiciones en vivo', () async {
    final repository = FakeVehicles();
    final cubit = RouteCubit(
      repository,
      1,
      Trip(
        start: positionAt(0).recordedAt,
        end: positionAt(9).recordedAt,
        distanceKm: 5,
        maxSpeedKmh: 60,
      ),
    );
    addTearDown(cubit.close);

    repository.onRoute = () async => throw _failure;
    await cubit.load();
    expect((cubit.state.items.length, cubit.state.error, cubit.partialSince), (0, 'falló', null));

    repository.onRoute = () async => [positionAt(9), positionAt(0)];
    await cubit.load();
    expect((cubit.state.error, cubit.partialSince), (null, null));
    repository.live.add((vehicleId: 1, position: positionAt(10)));
    expect(cubit.state.items, hasLength(2));

    repository.onRoute = () async => [positionAt(9), positionAt(3)];
    await cubit.load();
    expect(cubit.partialSince, positionAt(3).recordedAt);
  });
}
