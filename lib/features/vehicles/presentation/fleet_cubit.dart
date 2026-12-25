import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/list_cubit.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';

/// La hora y el estado de la conexión con los que se decide quién está sin señal.
typedef SignalClock = ({DateTime now, bool offline});

/// La flota en memoria. Alimenta el mapa, la lista y el detalle, y se mueve con las posiciones en vivo.
class FleetCubit extends ListCubit<Vehicle> {
  FleetCubit(this._repository, {this._offline, this._now = DateTime.now})
    : super(_repository.list) {
    _clock = ValueNotifier(_readClock());
    // La señal se pierde sin que llegue nada: hay que volver a mirar la hora.
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
    _offline?.addListener(_tick);
    _subscriptions = [
      _repository.livePositions.listen(_onPosition),
      _repository.onReconnected.listen((_) => load()),
    ];
  }

  final VehicleRepository _repository;
  final ValueListenable<bool>? _offline;
  final DateTime Function() _now;
  late final ValueNotifier<SignalClock> _clock;
  late final Timer _timer;
  late final List<StreamSubscription<void>> _subscriptions;

  /// Avanza cada 30 s y al cambiar la conexión. No pasa por el estado: la lista no cambió.
  ValueListenable<SignalClock> get clock => _clock;

  SignalClock _readClock() => (now: _now(), offline: _offline?.value ?? false);

  void _tick() => _clock.value = _readClock();

  @override
  Future<void> load() async {
    await super.load();
    // En segundo plano el Timer no corre: al recargar, la hora puede ser de hace mucho.
    _tick();
  }

  // Mientras viajaba la respuesta pudo llegar una posición más nueva en vivo.
  @override
  List<Vehicle> merge(List<Vehicle> loaded) {
    final positions = {for (final v in state.items) v.id: v.lastPosition};
    return [for (final v in loaded) v.movedTo(positions[v.id])];
  }

  Future<String> create({
    required String plate,
    required String name,
    required double speedLimitKmh,
  }) async {
    final created = await _repository.create(
      plate: plate,
      name: name,
      speedLimitKmh: speedLimitKmh,
    );
    _put(created.vehicle);
    return created.deviceKey;
  }

  Future<String> regenerateKey(int id) async {
    final result = await _repository.regenerateKey(id);
    _put(result.vehicle);
    return result.deviceKey;
  }

  Future<void> save(Vehicle vehicle) async => _put(await _repository.update(vehicle));

  /// Guardar envía todo, y otra persona pudo cambiar lo que esta acción no toca: se parte de lo que
  /// tiene el servidor.
  Future<Vehicle> _current(Vehicle vehicle) async =>
      (await _repository.list()).where((v) => v.id == vehicle.id).firstOrNull ?? vehicle;

  Future<void> edit(
    Vehicle vehicle, {
    required String plate,
    required String name,
    required double speedLimitKmh,
  }) async => save(
    (await _current(vehicle)).copyWith(plate: plate, name: name, speedLimitKmh: speedLimitKmh),
  );

  Future<void> setActive(Vehicle vehicle, {required bool active}) async {
    if (active) return save((await _current(vehicle)).copyWith(active: true));
    await _repository.deactivate(vehicle.id);
    setSaved([for (final v in state.items) v.id == vehicle.id ? v.copyWith(active: false) : v]);
  }

  void _onPosition(LivePosition live) {
    if (state.items.any((v) => v.id == live.vehicleId)) {
      setItems([
        for (final v in state.items) v.id == live.vehicleId ? v.movedTo(live.position) : v,
      ]);
    } else if (!state.loading) {
      load(); // Un vehículo creado desde otro lugar.
    }
  }

  void _put(Vehicle vehicle) {
    final current = state.items.where((v) => v.id == vehicle.id).firstOrNull;
    setSaved(
      [...state.items.where((v) => v.id != vehicle.id), vehicle.movedTo(current?.lastPosition)]
        ..sort((a, b) => a.plate.compareTo(b.plate)),
    );
  }

  @override
  Future<void> close() {
    _timer.cancel();
    _offline?.removeListener(_tick);
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
