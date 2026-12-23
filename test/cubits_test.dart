import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flotas_lite_app/core/network/api_exception.dart';
import 'package:flotas_lite_app/core/submit_cubit.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert.dart';
import 'package:flotas_lite_app/features/alerts/presentation/alerts_cubit.dart';
import 'package:flotas_lite_app/features/geofences/domain/geofence.dart';
import 'package:flotas_lite_app/features/geofences/presentation/geofences_cubit.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle.dart';
import 'package:flotas_lite_app/features/vehicles/presentation/fleet_cubit.dart';
import 'package:flotas_lite_app/features/vehicles/presentation/history_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'fakes.dart';

const _failure = ApiException('falló');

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

  blocTest<SubmitCubit, SubmitState>(
    'SubmitCubit expone el error y permite limpiarlo',
    build: SubmitCubit.new,
    act: (c) async {
      expect(await c.run(() async => throw _failure), isFalse);
      c.clearError();
      expect(await c.run(() async {}), isTrue);
    },
    expect: () => const [
      SubmitState(submitting: true),
      SubmitState(error: _failure),
      SubmitState(),
      SubmitState(submitting: true),
      SubmitState(),
    ],
  );
}
