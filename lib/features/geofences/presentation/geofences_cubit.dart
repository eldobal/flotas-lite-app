import 'dart:async';

import 'package:latlong2/latlong.dart';

import '../../../core/list_cubit.dart';
import '../domain/geofence.dart';
import '../domain/geofence_repository.dart';

class GeofencesCubit extends ListCubit<Geofence> {
  GeofencesCubit(this._repository) : super(_repository.list) {
    _subscription = _repository.onReconnected.listen((_) => load());
  }

  final GeofenceRepository _repository;
  late final StreamSubscription<void> _subscription;

  /// Lo que tiene el servidor ahora, sin cambiar la lista en pantalla.
  Future<List<Geofence>> fetch() => _repository.list();

  Future<void> create({
    required String name,
    required List<LatLng> boundary,
    required bool alertOnEnter,
    required bool alertOnExit,
  }) async => _put(
    await _repository.create(
      name: name,
      boundary: boundary,
      alertOnEnter: alertOnEnter,
      alertOnExit: alertOnExit,
    ),
  );

  Future<void> save(Geofence geofence) async => _put(await _repository.update(geofence));

  /// Guardar envía todo, y otra persona pudo cambiar lo que esta acción no toca: se parte de lo que
  /// tiene el servidor.
  Future<Geofence> _current(Geofence geofence) async =>
      (await fetch()).where((g) => g.id == geofence.id).firstOrNull ?? geofence;

  Future<void> edit(
    Geofence geofence, {
    required String name,
    required List<LatLng> boundary,
    required bool alertOnEnter,
    required bool alertOnExit,
  }) async => save(
    (await _current(geofence)).copyWith(
      name: name,
      boundary: boundary,
      alertOnEnter: alertOnEnter,
      alertOnExit: alertOnExit,
    ),
  );

  Future<void> setActive(Geofence geofence, {required bool active}) async {
    if (active) return save((await _current(geofence)).copyWith(active: true));
    await _repository.deactivate(geofence.id);
    _put(geofence.copyWith(active: false));
  }

  void _put(Geofence geofence) {
    setSaved(
      [...state.items.where((g) => g.id != geofence.id), geofence]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
    );
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
