import 'package:latlong2/latlong.dart';

import '../../../core/list_cubit.dart';
import '../domain/geofence.dart';
import '../domain/geofence_repository.dart';

class GeofencesCubit extends ListCubit<Geofence> {
  GeofencesCubit(this._repository) : super(_repository.list);

  final GeofenceRepository _repository;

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

  Future<void> setActive(Geofence geofence, {required bool active}) async {
    if (active) return save(geofence.copyWith(active: true));
    await _repository.deactivate(geofence.id);
    _put(geofence.copyWith(active: false));
  }

  void _put(Geofence geofence) {
    if (isClosed) return;
    setItems(
      [...state.items.where((g) => g.id != geofence.id), geofence]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
    );
  }
}
