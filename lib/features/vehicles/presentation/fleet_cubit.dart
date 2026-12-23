import 'dart:async';

import '../../../core/list_cubit.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';

/// La flota en memoria. Alimenta el mapa, la lista y el detalle, y se mueve con las posiciones en vivo.
class FleetCubit extends ListCubit<Vehicle> {
  FleetCubit(this._repository) : super(_repository.list) {
    _subscriptions = [
      _repository.livePositions.listen(_onPosition),
      _repository.onReconnected.listen((_) => load()),
    ];
  }

  final VehicleRepository _repository;
  late final List<StreamSubscription<void>> _subscriptions;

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

  Future<void> save(Vehicle vehicle) async => _put(await _repository.update(vehicle));

  Future<void> setActive(Vehicle vehicle, {required bool active}) async {
    if (active) return save(vehicle.copyWith(active: true));
    await _repository.deactivate(vehicle.id);
    _update(vehicle.id, (v) => v.copyWith(active: false));
  }

  void _onPosition(LivePosition live) {
    if (state.items.any((v) => v.id == live.vehicleId)) {
      _update(live.vehicleId, (v) => v.movedTo(live.position));
    } else if (!state.loading) {
      load(); // Un vehículo creado desde otro lugar.
    }
  }

  void _put(Vehicle vehicle) {
    if (isClosed) return;
    final current = state.items.where((v) => v.id == vehicle.id).firstOrNull;
    setItems(
      [...state.items.where((v) => v.id != vehicle.id), vehicle.movedTo(current?.lastPosition)]
        ..sort((a, b) => a.plate.compareTo(b.plate)),
    );
  }

  void _update(int id, Vehicle Function(Vehicle) change) {
    if (isClosed) return;
    setItems([for (final v in state.items) v.id == id ? change(v) : v]);
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
